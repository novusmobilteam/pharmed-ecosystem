import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

enum StationPanelType { station, service, warehouse, branch }

class StationSetupNotifier extends ChangeNotifier with SidePanelMixin<void, StationPanelType> {
  int _activeIndex = 0;
  int get activeIndex => _activeIndex;
  set activeIndex(int value) {
    if (_activeIndex == value) return;
    _activeIndex = value;
    closePanel();
    notifyListeners();
  }

  /// Organizasyon ağacında seçili şube (null = tümü). İstasyon ve servis
  /// tabloları buna göre süzülür.
  int? _branchFilterId;
  int? get branchFilterId => _branchFilterId;

  void selectBranchFilter(int? branchId) {
    if (_branchFilterId == branchId) return;
    _branchFilterId = branchId;
    notifyListeners();
  }

  Station? _selectedStation;
  Station? get selectedStation => _selectedStation;

  HospitalService? _selectedService;
  HospitalService? get selectedService => _selectedService;

  Warehouse? _selectedWarehouse;
  Warehouse? get selectedWarehouse => _selectedWarehouse;

  Branch? _selectedBranch;
  Branch? get selectedBranch => _selectedBranch;

  void openStationPanel({Station? station}) {
    _selectedStation = station;
    openPanel(type: StationPanelType.station);
    notifyListeners();
  }

  void openServicePanel({HospitalService? service}) {
    _selectedService = service;
    openPanel(type: StationPanelType.service);
    notifyListeners();
  }

  void openWarehousePanel({Warehouse? warehouse}) {
    _selectedWarehouse = warehouse;
    openPanel(type: StationPanelType.warehouse);
    notifyListeners();
  }

  void openBranchPanel({Branch? branch}) {
    _selectedBranch = branch;
    openPanel(type: StationPanelType.branch);
    notifyListeners();
  }

  @override
  void closePanel() {
    _selectedStation = null;
    _selectedService = null;
    _selectedWarehouse = null;
    _selectedBranch = null;
    super.closePanel();
    notifyListeners();
  }
}
