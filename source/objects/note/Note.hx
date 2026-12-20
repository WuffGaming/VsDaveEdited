package objects.note;


import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxRect;
import objects.note.StrumNote;
import PlayState;

class Note extends FlxSprite
{
	public var strumTime:Float = 0;

	public var mustPress:Bool = false;
	public var finishedGenerating:Bool = false;
	public var noteData:Int = 0;
	public var canBeHit:Bool = false;
	public var tooLate:Bool = false;
	public var wasGoodHit:Bool = false;
	public var parentNote:Note; // Only if Sustain Note
	public var prevNote:Note;
	public var gapFix:Float = 0;
	public var scrollSpeed:Float = 1;

	public var sustainLength:Float = 0;
	public var isSustainNote:Bool = false;

	public var noteScore:Float = 1;

	public static var swagWidth:Float = 160 * 0.7;
	public static var PURP_NOTE:Int = 0;
	public static var GREEN_NOTE:Int = 2;
	public static var BLUE_NOTE:Int = 1;
	public static var RED_NOTE:Int = 3;

	public var noteID = 0;

	public var linkedStrumNote:StrumNote;

	public var rating:String = "shit";

	public function new(strumTime:Float, noteData:Int, ?prevNote:Note, ?sustainNote:Bool = false, ?musthit:Bool = true, noteStyle:String = "normal") //had to add a new variable to this because FNF dumb
	{
		super();

		if (prevNote == null)
			prevNote = this;

		this.prevNote = prevNote;
		isSustainNote = sustainNote;

		x += 50;
		// MAKE SURE ITS DEFINITELY OFF SCREEN?
		y -= 2000;
		this.strumTime = strumTime + Settings.data.offset;

		if (this.strumTime < 0 )
			this.strumTime = 0;

		this.noteData = noteData;

		var style:String = 'default';
		if (PlayState.instance != null)
			style = musthit ? PlayState.boyfriend.noteStyle : PlayState.dad.noteStyle;
		var dumbasspath:String = 'ui/game/notes/' + style;
		frames = Paths.getSparrowAtlas(dumbasspath);

		animation.addByPrefix('greenScroll', 'green0');
		animation.addByPrefix('redScroll', 'red0');
		animation.addByPrefix('blueScroll', 'blue0');
		animation.addByPrefix('purpleScroll', 'purple0');

		animation.addByPrefix('purpleholdend', 'pruple end hold');
		animation.addByPrefix('greenholdend', 'green hold end');
		animation.addByPrefix('redholdend', 'red hold end');
		animation.addByPrefix('blueholdend', 'blue hold end');

		animation.addByPrefix('purplehold', 'purple hold piece');
		animation.addByPrefix('greenhold', 'green hold piece');
		animation.addByPrefix('redhold', 'red hold piece');
		animation.addByPrefix('bluehold', 'blue hold piece');

		setGraphicSize(Std.int(width * 0.7));
		updateHitbox();
		antialiasing = true;

		noteID = noteData;
		switch (noteData)
		{
			case 0:
				animation.play('purpleScroll');
			case 1:
				animation.play('blueScroll');
			case 2:
				animation.play('greenScroll');
			case 3:
				animation.play('redScroll');
		}

		// trace(prevNote);

		// we make sure its downscroll and its a SUSTAIN NOTE (aka a trail, not a note)
		// and flip it so it doesn't look weird.
		// THIS DOESN'T FUCKING FLIP THE NOTE, CONTRIBUTERS DON'T JUST COMMENT THIS OUT JESUS
		if (Settings.data.downscroll && sustainNote) 
			flipY = true;

		if (isSustainNote && prevNote != null)
		{
			noteScore * 0.2;
			alpha = 0.6;

			x += width / 2;

			switch (noteData)
			{
				case 2:
					animation.play('greenholdend');
				case 3:
					animation.play('redholdend');
				case 1:
					animation.play('blueholdend');
				case 0:
					animation.play('purpleholdend');
			}

			updateHitbox();

			x -= width / 2;

			if (prevNote.isSustainNote)
			{
				switch (prevNote.noteData)
				{
					case 0:
						prevNote.animation.play('purplehold');
					case 1:
						prevNote.animation.play('bluehold');
					case 2:
						prevNote.animation.play('greenhold');
					case 3:
						prevNote.animation.play('redhold');
				}
				prevNote.antialiasing = false;
				if (prevNote.antialiasing) prevNote.gapFix = 1;
			}
			if (animation.curAnim.name.endsWith('end')) updateSustainLength();
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (mustPress)
		{
			// The * 0.5 is so that it's easier to hit them too late, instead of too early
			if (strumTime > Conductor.songPosition - Conductor.safeZoneOffset
				&& strumTime < Conductor.songPosition + (Conductor.safeZoneOffset * 0.5))
				canBeHit = true;
			else
				canBeHit = false;

			if (strumTime < Conductor.songPosition - Conductor.safeZoneOffset && !wasGoodHit)
				tooLate = true;
			else
				tooLate = false;
		}
		else
		{
			canBeHit = false;

			if (!wasGoodHit && !isSustainNote ? strumTime <= Conductor.songPosition : (strumTime > Conductor.songPosition - Conductor.safeZoneOffset))
			{
				if(!isSustainNote || prevNote.wasGoodHit)
					wasGoodHit = true;
			}
		}

		if (tooLate)
		{
			if (alpha > 0.3)
				alpha = 0.3;
		}
	}

	public function followStrum(strum:StrumNote) {
		linkedStrumNote = strum;
		var strumliney = strum.y;

		if(isSustainNote && strum.sustainReduce) clip(strum);

		x = strum.x + (isSustainNote ? width : 0);


		if (PlayState.downscroll)
			y = (strumliney - (Conductor.songPosition - strumTime) * (-0.45 * FlxMath.roundDecimal(PlayState.SONG.speed * scrollSpeed, 2)));
		else
			y = (strumliney - (Conductor.songPosition - strumTime) * (0.45 * FlxMath.roundDecimal(PlayState.SONG.speed * scrollSpeed, 2)));

		if (strum.copyAngle)
			angle = strum.angle;
		
		if (isSustainNote)
		{
			if (PlayState.downscroll) {
				if (animation.curAnim.name.endsWith("end") && prevNote != null)
					y += prevNote.height / 2;
				y += frameHeight / 2;
			}
			else {
				if (animation.curAnim.name.endsWith("end") && prevNote != null)
					y -= prevNote.height / 8;
				y -= frameHeight / 2;
			}
		}
	}

	public function updateSustainLength() {
		if (prevNote.isSustainNote && prevNote != null) {
			var scroll = FlxMath.roundDecimal(PlayState.SONG.speed * scrollSpeed, 2);
			var scaleThing:Float = Math.round((Conductor.stepCrochet) * (0.45 * scroll));
			prevNote.scale.y = scaleThing / prevNote.frameHeight;
			prevNote.updateHitbox();
			prevNote.scale.y += gapFix / frameHeight;
			if (prevNote.prevNote.isSustainNote) prevNote.prevNote.updateSustainLength();
		}
	}

	// i took some of this from nightmarevision
	public function clip(strum:StrumNote)
	{
		//organizational crap
		var strumMid = strum.y + Note.swagWidth / 2;
		var canFuckingClipAlready = PlayState.downscroll ? y - offset.y * scale.y + height >= strumMid : y + offset.y <= strumMid;

		// fuck off
		if (strum.sustainReduce && canFuckingClipAlready && wasGoodHit)
		{
			var swagRect:FlxRect = getRect();

			if (PlayState.downscroll) {
				swagRect.height = (strumMid - y) / scale.y;
				swagRect.y = frameHeight - swagRect.height;
			}
			else {
				swagRect.y = (strumMid - y) / scale.y;
				swagRect.height -= swagRect.y;
			}

			clipRect = swagRect;
		}
	}

	var _cacheRect:Null<FlxRect> = null; // jsut for pooling

	inline function getRect()
	{
		final rect = (clipRect ?? _cacheRect ?? (_cacheRect = FlxRect.get()));
		
		rect.x = 0;
		rect.y = 0;
		rect.width = frameWidth;
		rect.height = frameHeight;
		
		return rect;
	}
	@:noCompletion
	override function set_clipRect(rect:FlxRect):FlxRect
	{
		clipRect = rect;

		if (frames != null)
			frame = frames.frames[animation.frameIndex];

		return rect;
	}
}
