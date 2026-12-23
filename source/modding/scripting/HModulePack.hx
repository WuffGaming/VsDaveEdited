package modding.scripting;

import modding.scripting.HModule;
import insanity.Environment;

class HModulePack extends Environment {

    public override function new(?modulePaths:Array<String>) {
        super(null);
        for(path in modulePaths)
		{
			if (Assets.exists(path)) {
				var newModule:HModule = new HModule(Assets.getText(path), path, ['']);
				addModule(newModule);
				trace('loaded module $path');
			}
			#if debug 
			else
				 trace('$path was null'); 
			#end
		}
    }
}