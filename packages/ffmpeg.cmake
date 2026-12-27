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
        --disable-avfilter
        --disable-postproc
        --enable-small

        # 2) 视频解码：H.264 / HEVC / VP9（GTX 1060 NVDEC 全部支持硬解）
        --enable-decoder=h264,hevc,vp9
        --enable-parser=h264,hevc,vp9

        # 3) 音频解码：AAC / Opus / Vorbis / MP3
        --enable-decoder=aac,opus,vorbis,mp3
        --enable-parser=aac,opus,vorbis,mpegaudio

        # 4) D3D11VA 硬解（经 D3D11 Video API 调用 NVDEC）
        --enable-hwaccel=h264_d3d11va,h264_d3d11va2,hevc_d3d11va,hevc_d3d11va2,vp9_d3d11va,vp9_d3d11va2

        # 5) 容器：MP4/MOV/M4V、MKV/WebM（webm 是 matroska 子集）
        --enable-demuxer=mov,matroska

        # 6) 协议：只保留本地文件
        --enable-protocol=file

        # 7) 码流适配：MP4 封装的 H.264/HEVC/AAC 常见转换
        --enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc

        ${ffmpeg_lto}
        --extra-cflags='-Wno-error=int-conversion'
    BUILD_COMMAND ${MAKE}
    INSTALL_COMMAND ${MAKE} install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(ffmpeg)
cleanup(ffmpeg install)
