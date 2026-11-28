package modding;

import insanity.backend.Interp;
import insanity.Environment;
import insanity.Config;

class DaveInterp extends Interp {
	public function new(?environment:Environment, ?parent:Dynamic) {
		super(environment, parent);

		argumentOverflow = false;
		safeFunctions = true;
	}

    // do config stuff lol
    public static function init() {
        Config.typeProxy.set('lime.utils.Assets', HAssets);
		Config.typeProxy.set('openfl.utils.Assets', HAssets);
        Config.interpClass = modding.DaveInterp;
    }
}