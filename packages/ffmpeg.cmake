ExternalProject_Add(ffmpeg
    # DEPENDS 清空：FFmpeg 不再使用任何外部库
    GIT_REPOSITORY https://github.com/FFmpeg/FFmpeg.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--sparse --filter=tree:0"
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests/ref/fate"
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ${EXEC} CONF=1 <SOURCE_DIR>/configure
        --cross-prefix=${TARGET_ARCH}-
        --prefix=${MINGW_INSTALL_PREFIX}
        --arch=${TARGET_CPU}
        --target-os=mingw32
        --pkg-config-flags=--static
        --enable-cross-compile
        --enable-runtime-cpudetect

        # 1) 先全部禁用，再按白名单开启
        --disable-everything
        --disable-autodetect
        --disable-programs
        --disable-doc
        --disable-debug
        --disable-network
        --disable-avdevice
        --enable-avfilter
        --enable-small
        --enable-d3d11va

        # ★★★ 必须补：mpv 硬依赖，缺了 meson 检测不过 ★★★
        --enable-swscale
        --enable-swresample

        # 2) 视频解码
        --enable-decoder=h264,hevc,vp9,vp8
        --enable-parser=h264,hevc,vp9,vp8

        # 3) 音频解码：补 ac3/flac（mkv 蓝光 remux 极常见）
        --enable-decoder=aac,opus,vorbis,mp3,ac3,flac
        --enable-parser=aac,opus,vorbis,mpegaudio,ac3,flac

        # 4) D3D11VA 硬解
        --enable-hwaccel=h264_d3d11va,h264_d3d11va2,hevc_d3d11va,hevc_d3d11va2,vp9_d3d11va,vp9_d3d11va2

        # 5) 容器：保持与 VIDEO_EXTS 一致（见下方方案选择）
        --enable-demuxer=mov,matroska

        # 6) 协议
        --enable-protocol=file

        # 7) bsf：d3d11va 硬解必需（这个你已经对了）
        --enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc

        ${ffmpeg_lto}
        --extra-cflags='-Wno-error=int-conversion'
    BUILD_COMMAND ${MAKE}
    INSTALL_COMMAND ${MAKE} install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(ffmpeg)
cleanup(ffmpeg install)
