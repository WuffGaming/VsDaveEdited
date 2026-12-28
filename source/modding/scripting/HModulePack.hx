package modding.scripting;

import modding.scripting.HModule;
import insanity.Environment;

class HModulePack extends Environment {
	public var loadedModules:Array<HModule> = [];
	// jank so we dont load the same module twice
	public var loadedModuleNames:Array<String> = [];

    public override function new(?modulePaths:Array<String>) {
        super(null);
		getPaths(modulePaths);
		#if debug trace(loadedModules, loadedModuleNames); #end
		for (module in loadedModules) {
			addModule(module);
		}
    }
	private inline function getPaths(paths:Array<String>) {
		for(path in paths)
		{
			if ((path.endsWith('.hx') || path.endsWith('.hxc')) && Assets.exists(path)) {
				getModule(path);
			}
			else {
				#if debug trace('$path was found as a Directory! Attempting scan...'); #end
				getPaths(Assets.readDirectory(path + '/', ['.hx', '.hxc', ''], false));
			}
		}
	}
	private inline function getModule(path:String) {
		trace('$path was found as a Module! Attempting load...');
		var pack:Array<String> = path.replace('assets/classes/', '').replace('.hx', '').replace('.hxc', '').split('/');
		var lastElement = pack.pop();
		#if debug trace(lastElement, pack.join('.')); #end
		var newModule:HModule = new HModule(Assets.getText(path), lastElement, pack);
		if (loadedModuleNames.contains(pack.join('.') + '.' + lastElement)) {
			#if debug trace('Already found module $lastElement of ${pack.join('.')}'); #end
		}
		else {
			loadedModules.push(newModule);
			loadedModuleNames.push(pack.join('.') + '.' + lastElement);
		}
		#if debug trace('Successfully loaded $lastElement on $path!'); #end
	}
}