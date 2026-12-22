package objects.note;

import dave.DaveSprite;

class StrumNote extends DaveSprite
{
	public var sustainReduce:Bool = true;

	public var copyAngle:Bool = true;
	
	public function new(x:Float, y:Float)
	{
		super(x, y);
	}

	public override function playAnim(animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0) {

		super.playAnim(animName, force, reversed, frame);

		if(animation.curAnim != null) {
			centerOffsets();
			centerOrigin();
		}
	}
}
