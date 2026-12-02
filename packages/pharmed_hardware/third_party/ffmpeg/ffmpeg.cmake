# ffmpeg (kamera kaydi ve kamera testi) - client ve hw-test Windows paketine girer.
# Kayit icin ffmpeg ayri bir surec olarak calistirilir (RTSP -> MP4, yeniden kodlama yok).
#
# Kaynak: BtbN/FFmpeg-Builds, LGPL statik derleme (tek ffmpeg.exe, DLL gerekmez).
# Surum sabit (IEC 62304 SOUP): ayin son derlemeleri BtbN'de 2 yil saklanir.
# Ilk configure'da indirilir, SHA-256 dogrulanir, build klasorunde onbellege alinir;
# paket icinde <exe klasoru>/ffmpeg/ffmpeg.exe olarak durur (bkz. resolveFfmpegPath).
# Surum yukseltme ve ayrintilar: packages/pharmed_hardware/third_party/ffmpeg/README.md
#
# Indirmeden derlemek icin (ffmpeg pakete girmez): ortam degiskeni PHARMED_SKIP_FFMPEG=1

set(PHARMED_FFMPEG_TAG "autobuild-2026-11-30-12-45")
set(PHARMED_FFMPEG_NAME "ffmpeg-n8.1.3-1018-g945159fc5b-win64-lgpl-8.1")
set(PHARMED_FFMPEG_SHA256 "a38f0e8a61686838186ac51e7b81afe3e23a5950b5e9346b38114689da8e02bc")
set(PHARMED_FFMPEG_URL "https://github.com/BtbN/FFmpeg-Builds/releases/download/${PHARMED_FFMPEG_TAG}/${PHARMED_FFMPEG_NAME}.zip")

set(PHARMED_FFMPEG_ZIP "${CMAKE_BINARY_DIR}/${PHARMED_FFMPEG_NAME}.zip")
set(PHARMED_FFMPEG_ROOT "${CMAKE_BINARY_DIR}/ffmpeg-bundle")
set(PHARMED_FFMPEG_DIR "${PHARMED_FFMPEG_ROOT}/${PHARMED_FFMPEG_NAME}")

if(DEFINED ENV{PHARMED_SKIP_FFMPEG} AND NOT "$ENV{PHARMED_SKIP_FFMPEG}" STREQUAL "0")
  message(WARNING "PHARMED_SKIP_FFMPEG: ffmpeg pakete eklenmedi - kamera kaydi calismayacak.")
else()
  if(NOT EXISTS "${PHARMED_FFMPEG_DIR}/bin/ffmpeg.exe")
    # Onbellekteki arsiv bozuksa sil, yeniden indir.
    if(EXISTS "${PHARMED_FFMPEG_ZIP}")
      file(SHA256 "${PHARMED_FFMPEG_ZIP}" _pharmed_ffmpeg_hash)
      if(NOT _pharmed_ffmpeg_hash STREQUAL PHARMED_FFMPEG_SHA256)
        file(REMOVE "${PHARMED_FFMPEG_ZIP}")
      endif()
    endif()

    if(NOT EXISTS "${PHARMED_FFMPEG_ZIP}")
      message(STATUS "ffmpeg indiriliyor (~170 MB, yalnizca ilk derlemede): ${PHARMED_FFMPEG_URL}")
      file(DOWNLOAD "${PHARMED_FFMPEG_URL}" "${PHARMED_FFMPEG_ZIP}.part"
        TLS_VERIFY ON
        INACTIVITY_TIMEOUT 120
        STATUS _pharmed_ffmpeg_status)
      list(GET _pharmed_ffmpeg_status 0 _pharmed_ffmpeg_code)
      if(_pharmed_ffmpeg_code EQUAL 0)
        file(SHA256 "${PHARMED_FFMPEG_ZIP}.part" _pharmed_ffmpeg_hash)
        if(_pharmed_ffmpeg_hash STREQUAL PHARMED_FFMPEG_SHA256)
          file(RENAME "${PHARMED_FFMPEG_ZIP}.part" "${PHARMED_FFMPEG_ZIP}")
        else()
          message(WARNING "ffmpeg arsivinin SHA-256'si tutmadi (${_pharmed_ffmpeg_hash}); arsiv silindi.")
        endif()
      else()
        message(WARNING "ffmpeg indirilemedi: ${_pharmed_ffmpeg_status}")
      endif()
      file(REMOVE "${PHARMED_FFMPEG_ZIP}.part")
    endif()

    if(EXISTS "${PHARMED_FFMPEG_ZIP}")
      file(ARCHIVE_EXTRACT INPUT "${PHARMED_FFMPEG_ZIP}" DESTINATION "${PHARMED_FFMPEG_ROOT}"
        PATTERNS "${PHARMED_FFMPEG_NAME}/bin/ffmpeg.exe" "${PHARMED_FFMPEG_NAME}/LICENSE.txt")
    endif()
  endif()

  if(EXISTS "${PHARMED_FFMPEG_DIR}/bin/ffmpeg.exe")
    file(WRITE "${PHARMED_FFMPEG_DIR}/SURUM.txt"
      "${PHARMED_FFMPEG_NAME}\nKaynak: ${PHARMED_FFMPEG_URL}\nSHA-256 (zip): ${PHARMED_FFMPEG_SHA256}\nLisans: LGPL v3 (LICENSE.txt)\n")
    install(FILES
      "${PHARMED_FFMPEG_DIR}/bin/ffmpeg.exe"
      "${PHARMED_FFMPEG_DIR}/LICENSE.txt"
      "${PHARMED_FFMPEG_DIR}/SURUM.txt"
      DESTINATION "${CMAKE_INSTALL_PREFIX}/ffmpeg"
      COMPONENT Runtime)
  else()
    message(WARNING "ffmpeg pakete eklenemedi - kamera kaydi calismayacak (internet baglantisini kontrol edin).")
  endif()
endif()
