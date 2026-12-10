#!/bin/bash
# Sourced by swift.sh. Inspect only the selected developer tools; no OS changes.
copysaver_testing_options() {
    local developer_dir="$1"
    local frameworks="$developer_dir/Library/Developer/Frameworks"
    local dependencies support candidate
    testing_options=()
    if [ ! -d "$frameworks/Testing.framework" ]; then
        frameworks="$developer_dir/Platforms/MacOSX.platform/Developer/Library/Frameworks"
    fi
    if [ ! -f "$frameworks/Testing.framework/Testing" ]; then
        echo "Swift Testing.framework is missing from the selected developer tools: $developer_dir" >&2
        return 69
    fi
    if ! dependencies="$(/usr/bin/otool -L "$frameworks/Testing.framework/Testing" 2>&1)"; then
        echo "Cannot inspect the selected Swift Testing.framework: $frameworks" >&2
        return 69
    fi
    testing_options=(-Xswiftc -F -Xswiftc "$frameworks"
        -Xlinker -F -Xlinker "$frameworks"
        -Xlinker -rpath -Xlinker "$frameworks")

    # Older Swift Testing distributions do not depend on this separate library.
    # Require it only when the selected framework actually links against it.
    case "$dependencies" in
        *lib_TestingInterop.dylib*)
            support=""
            for candidate in "$frameworks/../usr/lib" "$frameworks/../../usr/lib" "$developer_dir/usr/lib"; do
                if [ -f "$candidate/lib_TestingInterop.dylib" ]; then
                    support="$candidate"
                    break
                fi
            done
            if [ -z "$support" ]; then
                echo "The selected Testing.framework requires lib_TestingInterop.dylib, but it is missing: $developer_dir" >&2
                return 69
            fi
            testing_options+=(-Xlinker -rpath -Xlinker "$support")
            ;;
    esac
}
