package;

import flixel.FlxSprite;

class TestSprite extends FlxSprite {
    public override function new(x:Float, y:Float) {
        super(x,y);
        trace('worked!');
    }
}