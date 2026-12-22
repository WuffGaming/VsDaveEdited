package dave;

import animate.FlxAnimate;

class DaveSprite extends FlxAnimate {

    public var animOffsets:Map<String, Array<Dynamic>>;

    public function new(?x:Float = 0, ?y:Float = 0)
	{
        super(x, y);
        animOffsets = new Map<String, Array<Dynamic>>();
    }

    public function loadFrames(path:String) {
        if (Paths.getSwfAtlas(path) != null)
            frames = Paths.getSwfAtlas(path);
        else if (Paths.getAnimateAtlas(path) != null)
            frames = Paths.getAnimateAtlas(path);
        else if (Paths.getSparrowAtlas(path) != null)
            frames = Paths.getSparrowAtlas(path);
        else
            throw 'Sheet could not be found!';
    }

    public function playAnim(animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0):Void
	{
        if (!animation.exists(animName))
			return;
		animation.play(animName, force, reversed, frame);

        // offset crud
		var daOffset = animOffsets.get(animName);
		if (animOffsets.exists(animName))
			offset.set(daOffset[0], daOffset[1]);
		else
			offset.set(0, 0);
    }

    public function addOffset(name:String, x:Float = 0, y:Float = 0)
	{
		animOffsets[name] = [x, y];
	}
}