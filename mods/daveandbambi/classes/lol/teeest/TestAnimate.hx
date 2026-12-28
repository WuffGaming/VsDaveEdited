package lol.teeest;

import animate.FlxAnimate;

class TestAnimate extends FlxAnimate {
    public override function new(x:Float, y:Float) {
        super(x,y);
        trace('worked!');
    }
}