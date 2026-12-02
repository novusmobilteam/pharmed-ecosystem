// [SWREQ-CAM-056] [SWREQ-CAM-060] [IEC 62304 §5.5]
// Kabin dizayn ekranındaki kamera formu: kamerayı bulma, kurma, kabin ataması,
// kaydet/sil. Bir form açılışı = bir notifier (panel State'i sahiplenir).
//
// Kurulum (yeni kamera ya da "Bağlantıyı Yeniden Kur"):
//   1. Ağdaki kameralar listelenir (SADP); teknisyen seçer ya da IP'yi elle girer.
//   2. Kamera fabrika ayarındaysa yönetici şifresini belirler; etkinse yönetici
//      hesabını girer. Otomatik kurulumu desteklemeyen cihazda doğrudan
//      kameranın izleme hesabı girilir.
//   3. Kaydet tek seferde: kontrol → etkinleştir → kayıt hesabı → (istenirse)
//      IP değişikliği → görüntü doğrulama → kaydet. Hata hangi adımdaysa
//      orada durur; tekrar denendiğinde tamamlanan adımlar kendini atlar.
//
// Kayıt, yalnızca canlı izleme yetkili `pharmed` hesabıyla yapılır; şifresini
// uygulama üretir ve güvenli depoda (DPAPI) tutar. Yönetici şifresi hiçbir
// yere kaydedilmez ve loglanmaz.
// Sınıf: Class B

import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart' hide TimeoutException;
import 'package:pharmed_hardware/pharmed_hardware.dart' show SadpDiscovery;
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/camera/camera_config.dart';
import '../../../../core/hardware/camera/camera_tester.dart';
import '../../../../core/mixins/api_request_mixin.dart';

enum CameraStream {
  main(101),
  sub(102);

  const CameraStream(this.channel);
  final int channel;

  static CameraStream fromChannel(int channel) => channel == 102 ? sub : main;
}

/// Seçilen kameranın kurulum durumu.
enum CameraSetupMode {
  /// Henüz kamera seçilmedi / kontrol edilmedi.
  unknown,

  /// Fabrika ayarında: yönetici şifresi belirlenecek.
  newCamera,

  /// Etkin: yönetici hesabı girilecek, kayıt hesabını uygulama açacak.
  existingCamera,

  /// Otomatik kurulumu desteklemeyen cihaz: izleme hesabı doğrudan girilir.
  manual,
}

enum CameraSetupStep { check, activate, account, changeIp, verify, save }

enum CameraSetupStepStatus { pending, running, done, failed, skipped }

class CameraFormNotifier extends ChangeNotifier with ApiRequestMixin {
  CameraFormNotifier({
    required ICameraDeviceRepository devices,
    required ICameraSecretStore secrets,
    required CameraTester tester,
    required ICameraSetupService setup,
    required List<CameraDevice> otherCameras,
    CameraDevice? existing,
    int? initialCabinId,
    CameraDeviceValidator validator = const CameraDeviceValidator(),
    CameraPasswordPolicy passwordPolicy = const CameraPasswordPolicy(),
  }) : _devices = devices,
       _secrets = secrets,
       _tester = tester,
       _setup = setup,
       _otherCameras = otherCameras,
       _validator = validator,
       _policy = passwordPolicy,
       _existing = existing,
       _id = existing?.id ?? _newId(),
       _name = existing?.name ?? contextlessL10n().cabinDesign_cameraSetup_defaultName(otherCameras.length + 1),
       _host = existing?.host ?? '',
       _httpPort = existing?.httpPort ?? 80,
       _macAddress = existing?.macAddress,
       _port = existing?.rtspPort ?? 554,
       _stream = CameraStream.fromChannel(existing?.channel ?? 101),
       _cabinIds =
           existing?.cabinIds.toSet() ??
           {
             if (initialCabinId != null && !otherCameras.any((c) => c.cabinIds.contains(initialCabinId)))
               initialCabinId,
           },
       _enabled = existing?.enabled ?? true,
       _setupActive = existing == null;

  static const _unit = LogUnit.camera;
  static const _swreq = 'SWREQ-CAM-060';

  /// Kayıt için kamerada açılan, yalnızca izleme yetkili hesap.
  static const recordingUsername = 'pharmed';

  /// Hikvision fabrika adresi. Kamera bu adresteyse ikinci kamera
  /// eklenebilsin diye adres değişikliği önerilir.
  static const factoryDefaultIp = '192.168.1.64';

  static const saveOp = OperationKey.custom('camera-form-save');
  static const deleteOp = OperationKey.custom('camera-form-delete');
  static const discoverOp = OperationKey.custom('camera-form-discover');
  static const checkOp = OperationKey.custom('camera-form-check');

  static final _rng = Random.secure();
  static String _newId() {
    final time = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final rand = List.generate(4, (_) => _rng.nextInt(36).toRadixString(36)).join();
    return 'cam$time$rand';
  }

  final ICameraDeviceRepository _devices;
  final ICameraSecretStore _secrets;
  final CameraTester _tester;
  final ICameraSetupService _setup;
  final List<CameraDevice> _otherCameras;
  final CameraDeviceValidator _validator;
  final CameraPasswordPolicy _policy;
  final CameraDevice? _existing;
  final String _id;
  bool _disposed = false;

  // ── Kayıt ayarları ────────────────────────────────────────────────────────

  String _name;
  int _port;
  CameraStream _stream;
  Set<int> _cabinIds;
  bool _enabled;

  bool get isEditing => _existing != null;
  String get name => _name;
  int get port => _port;
  CameraStream get stream => _stream;
  Set<int> get cabinIds => _cabinIds;
  bool get enabled => _enabled;
  CameraDevice? get existing => _existing;

  /// Başka bir kameraya atanmış kabin → o kamera (seçilemez).
  CameraDevice? ownerOfCabin(int cabinId) => _otherCameras.firstWhereOrNull((c) => c.cabinIds.contains(cabinId));

  // ── Kurulum ───────────────────────────────────────────────────────────────

  /// true → bağlantı kurulumu (seçim + kimlik bilgileri) formda açık.
  /// Yeni kamerada her zaman; düzenlemede "Bağlantıyı Yeniden Kur" ile.
  bool _setupActive;
  bool get setupActive => _setupActive;

  List<DiscoveredCamera> _discovered = const [];
  List<DiscoveredCamera> get discovered => _discovered;
  bool get hasSearched => operationStatus(discoverOp) != null;
  bool get isDiscovering => isLoading(discoverOp);
  String? get discoverError => isFailed(discoverOp) ? message(discoverOp) : null;

  String? _selectedMac;
  DiscoveredCamera? get selectedCamera => _discovered.firstWhereOrNull((c) => c.macAddress == _selectedMac);

  bool _manualEntry = false;
  bool get manualEntry => _manualEntry;

  String _host;
  String get host => _host;
  int _httpPort;
  String? _macAddress;

  CameraSetupMode _mode = CameraSetupMode.unknown;
  CameraSetupMode get mode => _mode;
  bool get isChecking => isLoading(checkOp);
  String? get checkError => isFailed(checkOp) ? message(checkOp) : null;

  // Yeni kamera
  String _newPassword = '';
  String _newPasswordConfirm = '';
  String get newPassword => _newPassword;
  String get newPasswordConfirm => _newPasswordConfirm;

  // Etkin kamera / elle kurulum
  String _accountUsername = 'admin';
  String _accountPassword = '';
  String get accountUsername => _accountUsername;
  bool get hasAccountPassword => _accountPassword.isNotEmpty;

  // IP değişikliği
  bool _changeIp = false;
  String _targetIp = '';
  bool get changeIp => _changeIp;
  String get targetIp => _targetIp;

  // Kaydet ilerlemesi
  final Map<CameraSetupStep, CameraSetupStepStatus> _steps = {};
  Map<CameraSetupStep, CameraSetupStepStatus> get steps => Map.unmodifiable(_steps);
  bool get showSteps => _steps.isNotEmpty;

  // ── Türetilmiş durum ──────────────────────────────────────────────────────

  bool get isSaving => isLoading(saveOp);
  bool get isDeleting => isLoading(deleteOp);
  bool get isBusy => isSaving || isDeleting || isChecking;

  String? get saveError => isFailed(saveOp) ? message(saveOp) : (isFailed(deleteOp) ? message(deleteOp) : null);

  /// Seçilen kamera bu bilgisayardan ulaşılamayan bir alt ağda.
  bool get selectedUnreachable => !_manualEntry && selectedCamera != null && !selectedCamera!.reachable;

  /// Ağda aynı IP'yi kullanan birden fazla cihaz var (fabrika adresinde iki kamera).
  bool get selectedHasDuplicateIp =>
      selectedCamera != null && _discovered.where((c) => c.ipAddress == selectedCamera!.ipAddress).length > 1;

  /// Kamera fabrika adresinde ya da adresi başka bir cihazla çakışıyor:
  /// IP değişikliği önerilir (ve alan varsayılan olarak açılır).
  bool get suggestIpChange => _host == factoryDefaultIp || selectedHasDuplicateIp;

  /// Şu an kurulu kameranın bu istasyonda tanımlı karşılığı (aynı MAC ya da IP).
  CameraDevice? definedAs(DiscoveredCamera cam) => [
    ?_existing,
    ..._otherCameras,
  ].firstWhereOrNull((c) => (c.macAddress != null && c.macAddress == cam.macAddress) || c.host == cam.ipAddress);

  // Şifre kuralları (ekranda anlık gösterilir)
  bool get pwLengthOk => _policy.lengthOk(_newPassword);
  bool get pwCharactersOk => _newPassword.isNotEmpty && _policy.charactersOk(_newPassword);
  bool get pwVarietyOk => _policy.varietyOk(_newPassword);
  bool get pwNoUsernameOk => _newPassword.isNotEmpty && _policy.notContainsUsername(_newPassword, 'admin');
  bool get pwMatchOk => _newPassword.isNotEmpty && _newPassword == _newPasswordConfirm;

  bool get _credentialsReady => switch (_mode) {
    CameraSetupMode.unknown => false,
    CameraSetupMode.newCamera => _policy.isValid(_newPassword) && pwMatchOk,
    CameraSetupMode.existingCamera || CameraSetupMode.manual =>
      _accountUsername.trim().isNotEmpty && _accountPassword.isNotEmpty,
  };

  bool get canSave {
    if (isBusy || _name.trim().isEmpty || _cabinIds.isEmpty) return false;
    if (!_setupActive) return true;
    if (_host.trim().isEmpty || selectedUnreachable) return false;
    if (_changeIp && _targetIp.trim().isEmpty) return false;
    return _credentialsReady;
  }

  // ── Düzenleme ─────────────────────────────────────────────────────────────

  void setName(String? v) => _edit(() => _name = v ?? '');
  void setPort(String? v) => _edit(() => _port = int.tryParse((v ?? '').trim()) ?? 0);
  void setStream(CameraStream v) => _edit(() => _stream = v);
  void setEnabled(bool v) => _edit(() => _enabled = v);

  void toggleCabin(int cabinId) {
    if (ownerOfCabin(cabinId) != null) return;
    _edit(() => _cabinIds = _cabinIds.contains(cabinId) ? ({..._cabinIds}..remove(cabinId)) : {..._cabinIds, cabinId});
  }

  void setNewPassword(String? v) => _edit(() => _newPassword = v ?? '');
  void setNewPasswordConfirm(String? v) => _edit(() => _newPasswordConfirm = v ?? '');
  void setAccountUsername(String? v) => _edit(() => _accountUsername = (v ?? '').trim());
  void setAccountPassword(String? v) => _edit(() => _accountPassword = v ?? '');
  void setChangeIp(bool v) => _edit(() {
    _changeIp = v;
    if (v && _targetIp.isEmpty) _targetIp = suggestedIp() ?? '';
  });
  void setTargetIp(String? v) => _edit(() => _targetIp = (v ?? '').trim());

  /// Elle IP girişi: adres değişince önceki kontrol sonucu geçersizdir.
  void setManualHost(String? v) => _edit(() {
    _host = (v ?? '').trim();
    _mode = CameraSetupMode.unknown;
    _macAddress = null;
    clearOperation(checkOp);
  });

  void setManualEntry(bool v) => _edit(() {
    _manualEntry = v;
    _selectedMac = null;
    _host = v ? _host : '';
    _mode = CameraSetupMode.unknown;
    clearOperation(checkOp);
  });

  void _edit(VoidCallback change) {
    if (isSaving || isDeleting) return;
    change();
    _steps.clear(); // eski ilerleme/hata artık geçerli değil
    clearOperation(saveOp);
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    // Şifreler bellekte kalmasın.
    _newPassword = _newPasswordConfirm = _accountPassword = '';
    super.dispose();
  }

  // ── Bağlantıyı yeniden kur (düzenleme) ───────────────────────────────────

  void startReconfigure() => _edit(() {
    _setupActive = true;
    _manualEntry = false;
    _selectedMac = null;
    _mode = CameraSetupMode.unknown;
    unawaited(discover());
  });

  void cancelReconfigure() => _edit(() {
    final e = _existing;
    if (e == null) return;
    _setupActive = false;
    _host = e.host;
    _httpPort = e.httpPort;
    _macAddress = e.macAddress;
    _mode = CameraSetupMode.unknown;
    _changeIp = false;
    _newPassword = _newPasswordConfirm = _accountPassword = '';
  });

  // ── Ağda arama ve seçim ───────────────────────────────────────────────────

  Future<void> discover() async {
    if (isDiscovering) return;
    await execute<List<DiscoveredCamera>>(
      discoverOp,
      operation: () => _setup.discover(),
      onData: (list) {
        _discovered = list;
        // Düzenlemede mevcut kamerayı listede önceden seç.
        final current = list.firstWhereOrNull(
          (c) => (_macAddress != null && c.macAddress == _macAddress) || (_selectedMac == null && c.ipAddress == _host),
        );
        if (_selectedMac == null && current != null && !_manualEntry) selectCamera(current);
        // Tek kamera varsa ve henüz bir şey seçilmediyse onu seç.
        if (_selectedMac == null && !_manualEntry && list.length == 1 && definedAs(list.single) == null) {
          selectCamera(list.single);
        }
      },
      onFailed: (e) => setFailed(discoverOp, message: _failureMessage(e)),
      swreq: 'SWREQ-CAM-064',
    );
  }

  void selectCamera(DiscoveredCamera cam) => _edit(() {
    _manualEntry = false;
    _selectedMac = cam.macAddress;
    _host = cam.ipAddress;
    _httpPort = cam.httpPort;
    // Alt ağ taramasında ARP'ta yoksa anahtar IP'den türetilir; MAC olarak saklanmaz.
    _macAddress = SadpDiscovery.normalizeMac(cam.macAddress);
    _mode = cam.activated ? CameraSetupMode.existingCamera : CameraSetupMode.newCamera;
    _accountUsername = 'admin';
    _changeIp = suggestIpChange;
    _targetIp = _changeIp ? (suggestedIp() ?? '') : '';
    clearOperation(checkOp);
  });

  /// Elle girilen adresi kontrol eder: kamera cevap veriyor mu, etkin mi.
  Future<void> checkManualHost() async {
    if (_host.isEmpty || isBusy) return;
    if (!_isValidIpOrHost(_host)) {
      setFailed(checkOp, message: contextlessL10n().cabinDesign_camera_invalidHostError);
      return;
    }
    await execute<CameraActivationState>(
      checkOp,
      operation: () => _setup.activationState(_endpoint),
      onData: (s) {
        _mode = s == CameraActivationState.notActivated ? CameraSetupMode.newCamera : CameraSetupMode.existingCamera;
        _changeIp = suggestIpChange;
        if (_changeIp && _targetIp.isEmpty) _targetIp = suggestedIp() ?? '';
      },
      onFailed: (e) {
        // ISAPI'yi desteklemeyen cihaz: kullanıcı adı/şifreyle elle devam.
        if (e is CameraSetupException && e.reason == CameraSetupFailureReason.notSupported) {
          _mode = CameraSetupMode.manual;
          _accountUsername = '';
          clearOperation(checkOp);
          return;
        }
        setFailed(checkOp, message: _failureMessage(e));
      },
      swreq: _swreq,
    );
  }

  /// Aynı alt ağda, bilinen kameralarla çakışmayan bir sonraki adres.
  String? suggestedIp() {
    final base = _Ipv4.parse(_host);
    if (base == null) return null;
    final taken = {
      ..._discovered.map((c) => c.ipAddress),
      ..._otherCameras.map((c) => c.host),
      factoryDefaultIp,
    };
    final start = _host == factoryDefaultIp ? 70 : base.last + 1;
    for (var last = start; last < 250; last++) {
      final candidate = base.withLast(last);
      if (!taken.contains(candidate)) return candidate;
    }
    return null;
  }

  CameraEndpoint get _endpoint => CameraEndpoint(_host, httpPort: _httpPort);

  // ── Kaydet ────────────────────────────────────────────────────────────────

  Future<CameraDevice?> save() async {
    if (!canSave) return null;
    return _setupActive ? _saveWithSetup() : _saveSettingsOnly();
  }

  /// Bağlantıya dokunmadan (ad, kabinler, akış...) kaydet. Kayıtlı şifreyle
  /// tek kare alınarak bağlantı doğrulanır.
  Future<CameraDevice?> _saveSettingsOnly() async {
    final device = _buildDevice(host: _host, username: _existing!.username);
    if (!_validate(device)) return null;

    final password = (await _secrets.readPassword(_id)).when(ok: (p) => p ?? '', error: (_) => '');
    if (password.isEmpty) {
      setFailed(saveOp, message: contextlessL10n().cabinDesign_cameraSetup_reconfigureRequiredError);
      return null;
    }

    CameraDevice? saved;
    await executeVoid(
      saveOp,
      operation: () async {
        // [SWREQ-CAM-055] Canlı kayıtla aynı RTSP/ffmpeg yolu.
        final shot = await _tester.takeSnapshot(CameraConfig.fromDevice(device, password));
        if (shot.isError) return shot;
        return _devices.save(device);
      },
      onSuccess: () => saved = device,
      onFailed: (e) => setFailed(saveOp, message: _failureMessage(e)),
      swreq: 'SWREQ-CAM-056',
    );
    if (saved != null) _logSaved(saved!);
    return saved;
  }

  Future<CameraDevice?> _saveWithSetup() async {
    final finalHost = _changeIp ? _targetIp.trim() : _host.trim();
    if (_changeIp && !_validateTargetIp(finalHost)) return null;
    if (!_validate(_buildDevice(host: finalHost, username: recordingUsername))) return null;

    _steps
      ..clear()
      ..addAll({
        for (final s in CameraSetupStep.values)
          s: switch (s) {
            CameraSetupStep.activate when _mode != CameraSetupMode.newCamera => CameraSetupStepStatus.skipped,
            CameraSetupStep.account when _mode == CameraSetupMode.manual => CameraSetupStepStatus.skipped,
            CameraSetupStep.changeIp when !_changeIp || finalHost == _host => CameraSetupStepStatus.skipped,
            _ => CameraSetupStepStatus.pending,
          },
      });
    setLoading(saveOp);

    final failure = await _runSetup(finalHost);
    if (failure != null) {
      final failedStep = _steps.entries.firstWhereOrNull((e) => e.value == CameraSetupStepStatus.running)?.key;
      if (failedStep != null) _steps[failedStep] = CameraSetupStepStatus.failed;
      setFailed(
        saveOp,
        message: _failureMessage(failure),
        logContext: {'step': failedStep?.name, ...failure.logContext},
      );
      return null;
    }
    final device = _buildDevice(host: finalHost, username: _savedUsername!);
    setSuccess(saveOp);
    _logSaved(device);
    return device;
  }

  String? _savedUsername;

  /// Adımları sırayla çalıştırır; hata olursa o adımın hatasını döner.
  Future<AppException?> _runSetup(String finalHost) async {
    // 1. Kontrol: kamera hâlâ aynı durumda mı (liste eski olabilir).
    if (_mode != CameraSetupMode.manual) {
      _begin(CameraSetupStep.check);
      final state = await _setup.activationState(_endpoint);
      final stateError = _errorOf(state);
      if (stateError != null) return stateError;
      if (state.data == CameraActivationState.activated && _mode == CameraSetupMode.newCamera) {
        // Liste/kontrol sonrası kamera başka yerden etkinleştirilmiş: yönetici
        // hesabı istenir. Teknisyen az önce girdiği şifreyi bilir.
        _mode = CameraSetupMode.existingCamera;
        _accountUsername = 'admin';
        _accountPassword = '';
        return CameraSetupException(
          message: 'Kamera zaten etkin',
          reason: CameraSetupFailureReason.alreadyActivated,
        );
      }
      if (state.data == CameraActivationState.notActivated && _mode == CameraSetupMode.existingCamera) {
        _mode = CameraSetupMode.newCamera;
        return CameraSetupException(message: 'Kamera etkin değil', reason: CameraSetupFailureReason.notActivated);
      }
      _done(CameraSetupStep.check);
    } else {
      _steps[CameraSetupStep.check] = CameraSetupStepStatus.skipped;
    }

    // 2. Etkinleştir.
    var admin = CameraCredentials(_accountUsername, _accountPassword);
    if (_mode == CameraSetupMode.newCamera) {
      _begin(CameraSetupStep.activate);
      final r = await _setup.activate(_endpoint, _newPassword);
      final e = _errorOf(r);
      if (e != null) return e;
      admin = CameraCredentials('admin', _newPassword);
      // Tekrar denemede etkinleştirme atlansın: artık etkin kamera, yönetici
      // hesabı az önce belirlenen.
      _mode = CameraSetupMode.existingCamera;
      _accountUsername = 'admin';
      _accountPassword = _newPassword;
      _done(CameraSetupStep.activate);
    }

    // 3. Kayıt hesabı.
    var recording = admin;
    if (_mode != CameraSetupMode.manual) {
      _begin(CameraSetupStep.account);
      final password = _policy.generate();
      final r = await _setup.ensureRecordingAccount(_endpoint, admin, username: recordingUsername, password: password);
      final e = _errorOf(r);
      if (e is CameraSetupException && e.reason == CameraSetupFailureReason.userManagementDenied) {
        // Girilen hesap yönetici değil (kurum kısıtlı bir hesap vermiş):
        // o hesapla kayıt yapılır.
        MedLogger.warn(
          unit: _unit,
          swreq: _swreq,
          message: 'Kayıt hesabı açılamadı, girilen hesap kullanılacak',
          context: {'cameraId': _id, 'username': admin.username},
        );
      } else if (e != null) {
        return e;
      } else {
        recording = CameraCredentials(recordingUsername, password);
      }
      _done(CameraSetupStep.account);
    }

    // 4. IP değişikliği.
    var endpoint = _endpoint;
    if (_steps[CameraSetupStep.changeIp] == CameraSetupStepStatus.pending) {
      _begin(CameraSetupStep.changeIp);
      final r = await _setup.changeIpAddress(_endpoint, admin, finalHost);
      final e = _errorOf(r);
      if (e != null) return e;
      endpoint = CameraEndpoint(finalHost, httpPort: _httpPort);
      // Tekrar denemede IP değişikliği atlansın.
      _host = finalHost;
      _changeIp = false;
      _done(CameraSetupStep.changeIp);
    }

    // 5. Görüntü doğrulama (canlı kayıtla aynı RTSP/ffmpeg yolu).
    _begin(CameraSetupStep.verify);
    var verified = await _verify(endpoint.host, recording);
    if (verified != null && recording.username == recordingUsername) {
      // Yeni hesap kameraya bir-iki saniyede yansıyabilir.
      await Future<void>.delayed(const Duration(seconds: 2));
      verified = await _verify(endpoint.host, recording);
      if (verified != null && _isAuthFailure(verified)) {
        // Bazı firmware'lerde izleme hesabının akış yetkisi kapalı gelir:
        // yönetici hesabıyla doğrulanıyorsa onunla devam.
        final withAdmin = await _verify(endpoint.host, admin);
        if (withAdmin == null) {
          MedLogger.warn(
            unit: _unit,
            swreq: _swreq,
            message: 'İzleme hesabıyla görüntü alınamadı, yönetici hesabı kullanılacak',
            context: {'cameraId': _id},
          );
          recording = admin;
          verified = null;
        }
      }
    }
    if (verified != null) return verified;
    _done(CameraSetupStep.verify);

    // 6. Kaydet: önce şifre, sonra tanım (tanımlı ama şifresiz kamera oluşmasın).
    _begin(CameraSetupStep.save);
    final pw = await _secrets.writePassword(_id, recording.password);
    final pwError = _errorOf(pw);
    if (pwError != null) return pwError;
    _savedUsername = recording.username;
    final saved = await _devices.save(_buildDevice(host: endpoint.host, username: recording.username));
    final saveError = _errorOf(saved);
    if (saveError != null) return saveError;
    _done(CameraSetupStep.save);

    _newPassword = _newPasswordConfirm = _accountPassword = '';
    return null;
  }

  Future<AppException?> _verify(String host, CameraCredentials creds) async {
    final device = _buildDevice(host: host, username: creds.username);
    return _errorOf(await _tester.takeSnapshot(CameraConfig.fromDevice(device, creds.password)));
  }

  static bool _isAuthFailure(AppException e) =>
      e is CameraRecordingException && e.reason == CameraRecordingFailureReason.authenticationFailed;

  void _begin(CameraSetupStep s) {
    _steps[s] = CameraSetupStepStatus.running;
    notifyListeners();
  }

  void _done(CameraSetupStep s) {
    _steps[s] = CameraSetupStepStatus.done;
    notifyListeners();
  }

  static AppException? _errorOf<T>(Result<T> r) => r.when(ok: (_) => null, error: (e) => e);

  CameraDevice _buildDevice({required String host, required String username}) => CameraDevice(
    id: _id,
    name: _name.trim(),
    host: host.trim(),
    username: username,
    cabinIds: _cabinIds,
    rtspPort: _port,
    channel: _stream.channel,
    enabled: _enabled,
    httpPort: _httpPort,
    macAddress: _macAddress,
  );

  bool _validate(CameraDevice device) {
    final validation = _validator.validate(device, others: _otherCameras);
    if (validation.isError) {
      setFailed(saveOp, message: _validationMessage(validation));
      return false;
    }
    return true;
  }

  bool _validateTargetIp(String ip) {
    final l10n = contextlessL10n();
    final target = _Ipv4.parse(ip);
    final current = _Ipv4.parse(_host);
    if (target == null) {
      setFailed(saveOp, message: l10n.cabinDesign_cameraSetup_invalidIpError);
      return false;
    }
    final mask = selectedCamera?.subnetMask ?? '255.255.255.0';
    if (current != null && !SadpDiscovery.sameSubnet(ip, _host, mask)) {
      setFailed(saveOp, message: l10n.cabinDesign_cameraSetup_ipNotInSubnetError);
      return false;
    }
    final owner = _otherCameras.firstWhereOrNull((c) => c.host == ip);
    if (owner != null) {
      setFailed(saveOp, message: l10n.cabinDesign_cameraSetup_ipTakenByCameraError(owner.name));
      return false;
    }
    return true;
  }

  static bool _isValidIpOrHost(String v) =>
      _Ipv4.parse(v) != null || RegExp(r'^[A-Za-z0-9]([A-Za-z0-9.-]{0,251}[A-Za-z0-9])?$').hasMatch(v);

  void _logSaved(CameraDevice device) => MedLogger.info(
    unit: _unit,
    swreq: 'SWREQ-CAM-056',
    message: isEditing ? 'Kamera güncellendi' : 'Kamera tanımlandı',
    context: {
      'cameraId': device.id,
      'name': device.name,
      'host': device.host,
      'username': device.username,
      'cabinIds': device.cabinIds.toList(),
    },
  );

  // ── Sil ───────────────────────────────────────────────────────────────────

  Future<bool> delete() async {
    if (!isEditing || isBusy) return false;
    var ok = false;
    await executeVoid(
      deleteOp,
      operation: () async {
        final r = await _devices.delete(_id);
        if (r.isError) return r;
        await _secrets.deletePassword(_id); // tanım gittiyse şifre sorunu kritik değil
        return const Result.ok(null);
      },
      onSuccess: () => ok = true,
      swreq: 'SWREQ-CAM-056',
    );
    if (ok) {
      MedLogger.info(unit: _unit, swreq: 'SWREQ-CAM-056', message: 'Kamera silindi', context: {'cameraId': _id});
    }
    return ok;
  }

  // ── Mesajlar ──────────────────────────────────────────────────────────────

  /// Teknisyene ne yapması gerektiğini söyleyen mesaj.
  String _failureMessage(AppException e) {
    final l10n = contextlessL10n();
    if (e is CameraSetupException) {
      return switch (e.reason) {
        CameraSetupFailureReason.discoveryFailed => l10n.cabinDesign_cameraSetup_discoveryFailedError,
        CameraSetupFailureReason.unreachable => l10n.cabinDesign_cameraSetup_unreachableError,
        CameraSetupFailureReason.notSupported => l10n.cabinDesign_cameraSetup_notSupportedError,
        CameraSetupFailureReason.alreadyActivated => l10n.cabinDesign_cameraSetup_alreadyActivatedError,
        CameraSetupFailureReason.notActivated => l10n.cabinDesign_cameraSetup_notActivatedError,
        CameraSetupFailureReason.passwordRejected => l10n.cabinDesign_cameraSetup_passwordRejectedError,
        CameraSetupFailureReason.authenticationFailed => l10n.cabinDesign_cameraSetup_authFailedError,
        CameraSetupFailureReason.accountLocked => l10n.cabinDesign_cameraSetup_accountLockedError,
        CameraSetupFailureReason.userManagementDenied => l10n.cabinDesign_cameraSetup_authFailedError,
        CameraSetupFailureReason.ipAddressInUse => l10n.cabinDesign_cameraSetup_ipInUseError(_targetIp),
        CameraSetupFailureReason.ipChangeTimeout => l10n.cabinDesign_cameraSetup_ipChangeTimeoutError(_targetIp),
        CameraSetupFailureReason.unexpected => l10n.cabinDesign_cameraSetup_unexpectedError,
      };
    }
    if (e is CameraRecordingException) {
      return switch (e.reason) {
        CameraRecordingFailureReason.authenticationFailed => l10n.cabinDesign_camera_testAuthFailedError,
        CameraRecordingFailureReason.startupTimeout => l10n.cabinDesign_camera_testTimeoutError,
        CameraRecordingFailureReason.ffmpegNotFound => l10n.cabinDesign_camera_testFfmpegMissingError,
        _ => l10n.cabinDesign_camera_testUnreachableError,
      };
    }
    return e.userMessage;
  }

  String _validationMessage(Result<void> r) {
    final e = r.when(ok: (_) => null, error: (e) => e);
    final l10n = contextlessL10n();
    if (e is! ValidationException) return e?.userMessage ?? l10n.cabinDesign_camera_saveFailedError;
    return switch (e.field) {
      'name' => l10n.cabinDesign_camera_nameRequiredError,
      'host' when e.value is CameraDevice => l10n.cabinDesign_camera_duplicateHostError(
        (e.value! as CameraDevice).name,
      ),
      'host' => l10n.cabinDesign_camera_invalidHostError,
      'rtspPort' => l10n.cabinDesign_camera_invalidPortError,
      'username' => l10n.cabinDesign_camera_usernameRequiredError,
      'cabinIds' when e.value is CameraDevice => l10n.cabinDesign_camera_cabinAlreadyAssignedError(
        (e.value! as CameraDevice).name,
      ),
      'cabinIds' => l10n.cabinDesign_camera_noCabinSelectedError,
      _ => e.userMessage,
    };
  }
}

/// IPv4 adresi (dört sekizli) — öneri ve alt ağ kontrolü için.
class _Ipv4 {
  const _Ipv4._(this.parts);
  final List<int> parts;

  static _Ipv4? parse(String s) {
    final p = s.trim().split('.');
    if (p.length != 4) return null;
    final n = p.map(int.tryParse).toList();
    if (n.any((x) => x == null || x < 0 || x > 255)) return null;
    return _Ipv4._(n.cast<int>());
  }

  int get last => parts[3];
  String withLast(int v) => '${parts[0]}.${parts[1]}.${parts[2]}.$v';
}
