# HOW 2 COMPILE:

Run THESE commands after installing Haxe 4.3.7 & Git:

ON WINDOWS:
    Download the [Visual Studio Build Tools](https://aka.ms/vs/17/release/vs_BuildTools.exe)
        - When prompted, select "Individual Components" and make sure to download the following:
        - MSVC v143 VS 2022 C++ x64/x86 build tools
        - Windows 10/11 SDK
    You will probably have a much easier time compiling on Windows as that is the main operating system that I test with.

haxelib --global install hmm
haxelib --global run hmm setup
hmm install (NOTE DONT COPY: IF YOU RUN INTO AN ERROR, RERUN THE COMMAND!)
haxelib run lime rebuild cpp -clean
haxelib run lime setup

You should be able to build with "Lime Test Windows" and enjoy!

IF YOU RUN INTO LIME-RELATED ISSUES: 
If it's a submodule issue, your path is probably too long for your operating system. Move the entire project to a shorter path and reinstall Lime.