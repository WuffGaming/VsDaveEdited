package modding.scripting;

import modding.scripting.HModulePack;

class GlobalClasses {
    public static var globalModules:HModulePack;

    public static function init() {
        globalModules = new HModulePack(Assets.readDirectory("assets/classes/", ['.hx', '.hxc', ''], false));

        globalModules.start();
    }
}