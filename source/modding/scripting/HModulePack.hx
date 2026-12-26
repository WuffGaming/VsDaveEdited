package modding.scripting;

import modding.scripting.HModule;
import insanity.Environment;

class HModulePack extends Environment {

    public override function new(?modulePaths:Array<String>) {
        super(null);
        for(path in modulePaths)
		{
			if (Assets.exists(path)) {
				var pack:Array<String> = path.replace('assets/classes/', '').replace('.hx', '').replace('.hxc', '').split('/');
				var newModule:HModule = new HModule(Assets.getText(path), path, pack);
				addModule(newModule);
				#if debug trace('loaded module $path'); #end
			}
			#if debug 
			else
				 trace('$path was null'); 
			#end
		}
    }
}