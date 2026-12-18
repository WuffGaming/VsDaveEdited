package;
import objects.Stage;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.text.FlxText;
import flixel.sound.FlxSoundGroup;
import flixel.math.FlxPoint;
import openfl.geom.Point;
import flixel.*;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.math.FlxMath;
import flixel.util.FlxStringUtil;
 /**
 hey you fun commiting people, 
 i don't know about the rest of the mod but since this is basically 99% my code 
 i do not give you guys permission to grab this specific code and re-use it in your own mods without asking me first.
 the secondary dev, ben
*/

import objects.Character;
import objects.HealthIcon;
import objects.note.StrumNote;

class CharacterInSelect
{
	public var names:Array<String>;
	public var noteMs:Array<Array<Float>>;
	public var polishedNames:Array<String>;
	public var noteSkin:Array<String>;
	public var offsets:Array<Array<Float>>;

	public function new(names:Array<String>, noteMs:Array<Array<Float>>, polishedNames:Array<String>, noteSkin:Array<String>, offsets:Array<Array<Float>>)
	{
		this.names = names;
		this.noteMs = noteMs;
		this.polishedNames = polishedNames;
		this.noteSkin = noteSkin;
		this.offsets = offsets;
	}
}

class CharacterSelectState extends MusicBeatState
{
	public var char:Character;
	public var current:Int = 0;
	public var curForm:Int = 0;
	public var notemodtext:FlxText;
	public var characterText:FlxText;

	public var funnyIconMan:HealthIcon;

	var strummies:FlxTypedGroup<FlxSprite>;

	var selectList:Array<String> = CoolUtil.coolTextFile(Paths.txt('select/selectList'));

	var notestuffs:Array<String> = ['LEFT', 'DOWN', 'UP', 'RIGHT'];

	public var isDebug:Bool = false; //CHANGE THIS TO FALSE BEFORE YOU COMMIT RETARDS

	public var PressedTheFunny:Bool = false;

	var selectedCharacter:Bool = false;

	private var camHUD:FlxCamera;
	private var camGame:FlxCamera;

	var currentSelectedCharacter:CharacterInSelect;

	var noteMsTexts:FlxTypedGroup<FlxText> = new FlxTypedGroup<FlxText>();

	//it goes left,right,up,down
	
	public var characters:Array<CharacterInSelect> = [];
	
	public function new() 
	{
		super();
	}
	
	override public function create():Void 
	{
		super.create();

		Conductor.changeBPM(110);

		camGame = new FlxCamera();
		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;
		FlxG.cameras.reset(camGame);
		FlxG.cameras.add(camHUD);

		parseCharacterData();

		currentSelectedCharacter = characters[current];

		FlxG.sound.playMusic(Paths.music("goodEnding"),1,true);

		var stage = new Stage('daveHouse', false);
		add(stage);

		FlxG.camera.zoom = 0.75;
		camHUD.zoom = 0.75;

		strummies = new FlxTypedGroup<FlxSprite>();
		strummies.cameras = [camHUD];
		add(strummies);
		
		notemodtext = new FlxText((FlxG.width / 3.5) + 80, 40, 0, "1.00x       1.00x        1.00x       1.00x", 30);
		notemodtext.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, RIGHT, FlxTextBorderStyle.OUTLINE,FlxColor.BLACK);
		notemodtext.scrollFactor.set();
		notemodtext.alpha = 0;
		notemodtext.y -= 10;
		FlxTween.tween(notemodtext, {y: notemodtext.y + 10, alpha: 1}, 1, {ease: FlxEase.circOut, startDelay: 0.5 + (0.2 * 0)});
		notemodtext.cameras = [camHUD];
		add(notemodtext);
		
		characterText = new FlxText((FlxG.width / 9) - 50, (FlxG.height / 8) - 225, "Boyfriend");
		characterText.font = 'Comic Sans MS Bold';
		characterText.setFormat(Paths.font("comic.ttf"), 90, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		characterText.autoSize = false;
		characterText.fieldWidth = 1080;
		characterText.borderSize = 7;
		characterText.screenCenter(X);
		characterText.cameras = [camHUD];
		add(characterText);

		funnyIconMan = new HealthIcon('bf', true);
		funnyIconMan.sprTracker = characterText;
		funnyIconMan.cameras = [camHUD];
		funnyIconMan.visible = false;
		add(funnyIconMan);

		var tutorialThing:FlxSprite = new FlxSprite(-130, -90).loadGraphic(Paths.image('characterSelect/charSelectGuide'));
		tutorialThing.setGraphicSize(Std.int(tutorialThing.width * 1.5));
		tutorialThing.antialiasing = true;
		tutorialThing.cameras = [camHUD];
		add(tutorialThing);

		updateBF();
	}

	private function generateStaticArrows(noteSkin:String):Void
	{
		strummies.killMembers();
		strummies.clear();
		for (i in 0...4)
		{
			// FlxG.log.add(i);
			var babyArrow:StrumNote = new StrumNote(0, 0);

			babyArrow.frames = Paths.getSparrowAtlas('ui/game/notes/' + noteSkin);
			babyArrow.animation.addByPrefix('green', 'arrowUP');
			babyArrow.animation.addByPrefix('blue', 'arrowDOWN');
			babyArrow.animation.addByPrefix('purple', 'arrowLEFT');
			babyArrow.animation.addByPrefix('red', 'arrowRIGHT');

			babyArrow.antialiasing = true;
			babyArrow.setGraphicSize(Std.int(babyArrow.width * 0.7));

			babyArrow.x += objects.note.Note.swagWidth * i;
			switch (Math.abs(i))
			{
				case 0:
					babyArrow.animation.addByPrefix('static', 'arrowLEFT');
					babyArrow.animation.addByPrefix('pressed', 'left press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'left confirm', 24, false);
				case 1:
					babyArrow.animation.addByPrefix('static', 'arrowDOWN');
					babyArrow.animation.addByPrefix('pressed', 'down press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'down confirm', 24, false);
				case 2:
					babyArrow.animation.addByPrefix('static', 'arrowUP');
					babyArrow.animation.addByPrefix('pressed', 'up press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'up confirm', 24, false);
				case 3:
					babyArrow.animation.addByPrefix('static', 'arrowRIGHT');
					babyArrow.animation.addByPrefix('pressed', 'right press', 24, false);
					babyArrow.animation.addByPrefix('confirm', 'right confirm', 24, false);
			}
			babyArrow.updateHitbox();
			babyArrow.scrollFactor.set();
			babyArrow.ID = i;
	
			babyArrow.animation.play('static');
			babyArrow.x += 50;
			babyArrow.x += ((FlxG.width / 3.5));
			babyArrow.y -= 10;
			babyArrow.alpha = 0;
			FlxTween.tween(babyArrow, {y: babyArrow.y + 10, alpha: 1}, 0.2, {ease: FlxEase.circOut, startDelay: (0.2 * i)});
			babyArrow.cameras = [camHUD];
			strummies.add(babyArrow);
		}
	}
	override public function update(elapsed:Float):Void 
	{
		super.update(elapsed);
		//FlxG.camera.focusOn(FlxG.ce);

		if (FlxG.keys.justPressed.ESCAPE)
		{
			LoadingState.loadAndSwitchState(new FreeplayState());
		}

		if(controls.LEFT_P && !PressedTheFunny)
		{
			if(!char.nativelyPlayable)
			{
				char.playAnim('singRIGHT', true);
			}
			else
			{
				char.playAnim('singLEFT', true);
			}

		}
		if(controls.RIGHT_P && !PressedTheFunny)
		{
			if(!char.nativelyPlayable)
			{
				char.playAnim('singLEFT', true);
			}
			else
			{
				char.playAnim('singRIGHT', true);
			}
		}
		if(controls.UP_P && !PressedTheFunny)
		{
			char.playAnim('singUP', true);
		}
		if(controls.DOWN_P && !PressedTheFunny)
		{
			char.playAnim('singDOWN', true);
		}
		if (controls.ACCEPT)
		{
			if (PressedTheFunny)
			{
				return;
			}
			else
			{
				PressedTheFunny = true;
			}
			selectedCharacter = true;
			var heyAnimation:Bool = char.animation.getByName("hey") != null; 
			char.playAnim(heyAnimation ? 'hey' : 'singUP', true);
			FlxG.sound.music.stop();
			FlxG.sound.play(Paths.music('gameOverEnd'));
			new FlxTimer().start(1.9, endIt);
		}
		if (FlxG.keys.justPressed.LEFT && !selectedCharacter)
		{
			curForm = 0;
			current--;
			if (current < 0)
				current = characters.length - 1;
			updateBF();
			FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		}

		if (FlxG.keys.justPressed.RIGHT && !selectedCharacter)
		{
			curForm = 0;
			current++;
			if (current > characters.length - 1)
				current = 0;

			updateBF();
			FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		}
		if (FlxG.keys.justPressed.DOWN && !selectedCharacter)
		{
			curForm--;
			if (curForm < 0)
			{
				curForm = characters[current].names.length - 1;
			}
			updateBF();
			FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		}

		if (FlxG.keys.justPressed.UP && !selectedCharacter)
		{
			curForm++;
			if (curForm > characters[current].names.length - 1)
			{
				curForm = 0;
			}
			updateBF();
			FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		}
	}

	public function updateBF()
	{
		funnyIconMan.color = FlxColor.WHITE;
		currentSelectedCharacter = characters[current];
		characterText.text = currentSelectedCharacter.polishedNames[curForm];
		if (char != null)
			char.destroy();
		char = new Character(FlxG.width / 2, FlxG.height / 2, currentSelectedCharacter.names[curForm], true);
		char.screenCenter();
		char.y = 450;

		char.x += char.gameOffset[0];
		char.y += char.gameOffset[1];
		
		add(char);

		generateStaticArrows(currentSelectedCharacter.noteSkin[curForm]);

		funnyIconMan.animation.play(char.curCharacter);
		characterText.screenCenter(X);
		notemodtext.text = FlxStringUtil.formatMoney(currentSelectedCharacter.noteMs[curForm][0]) + "x       " + FlxStringUtil.formatMoney(currentSelectedCharacter.noteMs[curForm][1]) + "x        " + FlxStringUtil.formatMoney(currentSelectedCharacter.noteMs[curForm][2]) + "x       " + FlxStringUtil.formatMoney(currentSelectedCharacter.noteMs[curForm][3]) + "x";
	}

	override function beatHit()
	{
		super.beatHit();
		if (char != null && !selectedCharacter && curBeat % 2 == 0)
		{
			char.playAnim('idle', true);
		}
	}
	
	
	public function endIt(e:FlxTimer = null)
	{
		trace("ENDING");
		PlayState.characteroverride = currentSelectedCharacter.names[0];
		PlayState.formoverride = currentSelectedCharacter.names[curForm];
		PlayState.curmult = currentSelectedCharacter.noteMs[curForm];
		LoadingState.loadAndSwitchState(new PlayState());
	}

	function parseCharacterData() {
		for (characterGroup in selectList) {
			var group:SelectGroup = cast Paths.loadJSON('select/lists/$characterGroup');

			var names:Array<String> = [];
			var displayNames:Array<String> = [];
			var noteMses:Array<Array<Float>> = [];
			var noteSkins:Array<String> = [];
			var offsets:Array<Array<Float>> = [];

			for (char in group.characters) {
				char.name == null ? names.push('bf') : names.push(char.name);
				char.displayName == null ? displayNames.push('Boyfriend') : displayNames.push(char.displayName);
				char.noteMs == null ? noteMses.push([1, 1, 1, 1]) : noteMses.push(char.noteMs);
				char.noteSkin == null ? noteSkins.push('default') : noteSkins.push(char.noteSkin);
				char.offsets == null ? offsets.push([0, 0]) : offsets.push(char.offsets);
			}

			characters.push(new CharacterInSelect(names, noteMses, displayNames, noteSkins, offsets));
		}
	}
	
}

typedef SelectGroup = {
	var characters:Array<SelectCharacter>;
}

typedef SelectCharacter = {
	var name:String;

	var displayName:String;

	var noteSkin:String;

	var noteMs:Array<Float>;

	var offsets:Array<Float>;
}