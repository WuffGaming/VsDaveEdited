package objects;

import flixel.util.FlxColor;
import animate.FlxAnimate;

class Character extends FlxAnimate
{
	// Character State Stuff
	public var isPlayer:Bool = false;
	public var isStunned:Bool = false;
	public var isDead:Bool = false;
	public var canDance:Bool = true;
	public var canSing:Bool = true;
	public var canMove:Bool = true;

	// Information stuff
	public var curCharacter:String = 'bf';
	public var icon:String = 'face';
	public var altIcon:String = 'bf-old';
	public var iconColor:Null<FlxColor> = null;
	public var noteStyle:String = 'default';
	public var deadForm:String = 'bf-dead';
	
	// Dance/Sing Stuff
	public var danceSequence:Array<String> = ['idle'];
	public var dancePos:Int = 0;
	public var dancingBeat:Int = 2;
	public var holdTimer:Float = 0;
	public var singTimer:Float = 0;
	public var nativelyPlayable:Bool = false;
	public var useVSliceSustains = false;

	// Offset Stuff
	public var globalOffset:Array<Float> = [0, 0];
	public var gameOffset:Array<Float> = [0, 0];
	public var camOffset:Array<Float> = [0, 0];
	public var animOffsets:Map<String, Array<Dynamic>>;

	public function new(x:Float, y:Float, ?character:String = "bf", ?isPlayer:Bool = false)
	{
		super(x, y);

		animOffsets = new Map<String, Array<Dynamic>>();
		curCharacter = character;
		this.isPlayer = isPlayer;

		if (!Assets.exists(Paths.json('characters/${curCharacter}')))
			curCharacter = 'bf';

		antialiasing = true;

		parseDataFile();
		dance();

		if(isPlayer)
		{
			flipX = !flipX;
		}
	}

	public function parseDataFile()
	{
		#if debug trace('PARSING CHARACTER: ' + curCharacter); #end
		
		var data:CharacterData = cast Paths.loadJSON('characters/$curCharacter');
		if (data == null) curCharacter = 'bf'; data = cast Paths.loadJSON('characters/$curCharacter');

		applyStageMatrix = data.applyStageMatrix == null ? false : data.applyStageMatrix;

		danceSequence = data.danceSequence == null ? ['idle'] : data.danceSequence;

		dancingBeat = data.dancingBeat == null ? 2 : data.dancingBeat;

		dancingBeat *= 4; // beats are probably easier to calculate than steps but if someone really wants dance every beat they can just put 0.25

		antialiasing = data.antialiasing == null ? true : data.antialiasing;

		nativelyPlayable = data.nativelyPlayable == null ? false : data.nativelyPlayable;

		flipX = data.flipX == null ? false : data.flipX;

		useVSliceSustains = data.vsliceHold == null ? false : data.vsliceHold; // add normal

		noteStyle = data.noteStyle == null ? 'default' : data.noteStyle; // add hard

		altIcon = data.altIcon == null ? 'bf-old' : data.altIcon; // add extreme

		deadForm = data.deathSkin == null ? 'bf-dead' : data.deathSkin; // add impossible

		icon = data.icon;

		iconColor = data.iconColor;

		// charScale doesnt need to be global lmao?
		var charScale = data.scale == null ? 1 : data.scale; // add gubby

		try {
			if (Paths.getSwfAtlas(data.path) != null)
				frames = Paths.getSwfAtlas(data.path);
			else if (Paths.getAnimateAtlas(data.path) != null)
				frames = Paths.getAnimateAtlas(data.path);
			else if (Paths.getSparrowAtlas(data.path) != null)
				frames = Paths.getSparrowAtlas(data.path);
			else
				throw 'Sheet could not be found!';
		}
		catch (e) {
			trace(e.details());
			curCharacter = 'bf';
			parseDataFile();
			return;
		}
		if (frames != null) {
			for (anim in data.animations)
			{
				var offset = anim.offset == null ? [0,0] : anim.offset;
				if ((isPlayer && !nativelyPlayable || !isPlayer && nativelyPlayable) && anim.flippedOffset != null)
					offset = anim.flippedOffset;
				var frameRate = anim.frameRate == null ? 24 : anim.frameRate;
				var looped = anim.looped == null ? false : anim.looped;
				var flipx = anim.flipX == null ? false : anim.flipX;
				var flipy = anim.flipY == null ? false : anim.flipY;
				var useLabel = anim.label == null ? false : anim.label;

				if (!isAnimate) {
					if (anim.indices != null)
						animation.addByIndices(anim.name, anim.prefix, anim.indices, "", frameRate, looped, flipx, flipy);
					else
						animation.addByPrefix(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
				}
				else {
					if (useLabel) {
						if (anim.indices != null)
							this.anim.addByFrameLabelIndices(anim.name, anim.prefix, anim.indices, frameRate, looped, flipx, flipy);
						else
							this.anim.addByFrameLabel(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
					}
					else {
						if (anim.indices != null)
							this.anim.addBySymbolIndices(anim.name, anim.prefix, anim.indices, frameRate, looped, flipx, flipy);
						else
							this.anim.addBySymbol(anim.name, anim.prefix, frameRate, looped, flipx, flipy);
					}
				}
				addOffset(anim.name, anim.offset[0], anim.offset[1]);
			}
		}
		else {
			curCharacter = 'bf';
			parseDataFile();
			return;
		}

		// this is technically very useless
		if (data.scaleSize)
			scale.set(charScale, charScale); // scale can be a float
		else
			setGraphicSize(Std.int(width * charScale), Std.int(height * charScale)); // setGraphicSize cannot

		updateHitbox();

		// you deadass gotta check everything bro
		globalOffset = data.globalOffset == null ? [0,0] : data.globalOffset;
		gameOffset = data.gameOffset == null ? globalOffset : data.gameOffset; // we already checked for if globalOffset is null so we can just use that Lol
		camOffset = data.camOffset == null ? [0,0] : data.camOffset;

		playAnim(danceSequence[0]);
	}

	override function update(elapsed:Float)
	{
		if (animation == null || animation.curAnim == null)
		{
			super.update(elapsed);
			return;
		}
		
		if (canMove) {
			if (singTimer > 0)
				singTimer -= 0.05;
			
			if (animation.curAnim.name.startsWith('sing'))
			{
				holdTimer += elapsed;
			}

			var stepWait:Float = 4;
			if (holdTimer >= Conductor.stepCrochet * stepWait * 0.001)
			{

				if (singTimer <= 0) {
					dance();
					holdTimer = 0;
				}
			}

			if (isDead && animation.curAnim.name == 'firstDeath' && animation.curAnim.finished)
			{
				playAnim('deathLoop');
			}
		}
		super.update(elapsed);
	}

	/**
	 * FOR DANCING SHIT
	 */
	public function dance()
	{
		try {
			if (canDance)
			{
				if (animation.exists(danceSequence[dancePos]))
					playAnim(danceSequence[dancePos], true);

				dancePos++;

				if (dancePos >= danceSequence.length) dancePos = 0;
			}
		}
		catch(e) {
			trace(e.details());
		}
	}

	public function playAnim(animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0):Void
	{
		if (!animation.exists(animName) || animName.toLowerCase().startsWith('idle') && !canDance || animName.toLowerCase().startsWith('sing') && !canSing)
			return;
		animation.play(animName, force, reversed, frame);
	
		// offset crud
		var daOffset = animOffsets.get(animName);
		if (animOffsets.exists(animName))
		{
			if (isPlayer)
			{
				if(!nativelyPlayable)
				{
					offset.set((daOffset[0] * -1) + globalOffset[0], daOffset[1] + globalOffset[1]);
				}
				else
				{
					offset.set(daOffset[0] + globalOffset[0], daOffset[1] + globalOffset[1]);
				}
			}
			else
			{
				if(nativelyPlayable)
				{
					offset.set((daOffset[0] * -1), daOffset[1]);
				}
				else
				{
					offset.set(daOffset[0], daOffset[1]);
				}
			}
		}
		else
			offset.set(0, 0);

		// loop crud
		if (animation.exists(animName + '-loop') && animation.finished)
		{
			animation.play(animName + '-loop', force, reversed, frame);
		}
	}

	public function addOffset(name:String, x:Float = 0, y:Float = 0)
	{
		animOffsets[name] = [x, y];
	}
}

typedef CharacterData =
{
	var path:String; // Path to the character's asset.

	var globalOffset:Array<Float>; // Offsets added directly to the pre-existing offset. Kept in for compatability reasons.
	var gameOffset:Array<Float>; // Proper offset
	var camOffset:Array<Float>; // Camera offset

	var ?danceSequence:Array<String>; // The animations that the character does, in order.

	var ?dancingBeat:Int; // When the character dances in the beat.

	var ?nativelyPlayable:Bool; // Can the character be played natively?

	var ?flipX:Bool; // Flip the character sprite?

	var ?vsliceHold:Bool; // Does the character have Vslice-like holding of the note?

	var ?antialiasing:Bool; // Alias the character?

	var ?applyStageMatrix:Bool; // Apply Stage Matrix? Only applies for TextureAtlas characters.

	var ?scaleSize:Bool; // Should you change the scale of the character or do setGraphicSize?

	var scale:Null<Float>; // Changes scale/graphicsize by amount.

	var noteStyle:String; // What style of notes should the character use?

	var altIcon:String; // Easter egg icon when you press 9 on the keyboard

	var icon:String; // What icon should be used?

	var iconColor:Null<FlxColor>; // The color of the icon

	var deathSkin:String; // What skin is used when character dies?

	var animations:Array<SpriteDefs.AnimationData>; // Array of all animations. Offsets are handled in the data/offsets
}