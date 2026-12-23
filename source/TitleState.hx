package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.display.FlxGridOverlay;
import flixel.addons.transition.FlxTransitionSprite.GraphicTransTileDiamond;
import flixel.addons.transition.FlxTransitionableState;
import flixel.addons.transition.TransitionData;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.group.FlxGroup;
import flixel.input.gamepad.FlxGamepad;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.sound.FlxSound;
import flixel.system.ui.FlxSoundTray;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import lime.app.Application;
import openfl.Assets;
#if desktop
import Discord.DiscordClient;
#end
import objects.Alphabet;
import modding.PolymodHandler;

class TitleState extends MusicBeatState
{
	public var titleData:TitleScreen;

	public var propArray:Array<FlxSprite> = [];

	static var initialized:Bool = false;

	var blackScreen:FlxSprite;
	var credGroup:FlxGroup;
	var credTextShit:Alphabet;
	var textGroup:FlxGroup;

	var curWacky:Array<String> = [];

	var wackyImage:FlxSprite;

	var fun:Int;

	var transitioning:Bool = true;

	override public function create():Void
	{
		curWacky = FlxG.random.getObject(getIntroTextShit());

		if (!initialized) {
			FlxSprite.defaultAntialiasing = true;
				
			FlxG.mouse.visible = false; 

			PolymodHandler.loadMods();

			PlayerSettings.init();

			// DEBUG BULLSHIT

			#if desktop
			DiscordClient.initialize();
			#end
				
			FlxG.save.bind('edited', 'daveandbambi');

			Settings.load();

			Highscore.load();
			
			modding.DaveInterp.init();

			GlobalScripts.init();

			modding.scripting.GlobalClasses.init();
		}

		titleData = Paths.loadJSON('menu/titleScreen');

		super.create();

		new FlxTimer().start(1, function(tmr:FlxTimer)
		{
			startIntro();
		});
	}

	function addProps() {
		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		if (titleData.props != null) for (prop in titleData.props) {
			var propSprite:FlxSprite = new FlxSprite(prop.position[0], prop.position[1]);
            if (prop.animations != null)
            {
                var tex:FlxAtlasFrames = Paths.getSparrowAtlas(prop.path);
                propSprite.frames = tex;
                if (propSprite.frames != null)
                    for (anim in prop.animations)
                    {
                        var frameRate = anim.frameRate == null ? 24 : anim.frameRate;
                        var looped = anim.looped == null ? false : anim.looped;

                        if (anim.indices != null)
                        {
                            propSprite.animation.addByIndices(anim.name, anim.prefix, anim.indices, "", frameRate, looped, anim.flipX);
                        }
                        else
                        {
                            propSprite.animation.addByPrefix(anim.name, anim.prefix, frameRate, looped, anim.flipX);
                        }
                        if (anim.offset != null)
                        {
                            propSprite.x += anim.offset[0];
                            propSprite.y += anim.offset[1];
                        }
                        propSprite.animation.play(anim.name, true);
                    }
            }
            else
            {
                propSprite.loadGraphic(Paths.image(prop.path));
            }

            if (prop.antialiasing != null)
                propSprite.antialiasing = prop.antialiasing;
            else
                propSprite.antialiasing = true;
            if (prop.scale != null)
                propSprite.scale.set(prop.scale[0], prop.scale[1]);

            if (prop.graphicSize != null)
                propSprite.setGraphicSize(Std.int(propSprite.width * prop.graphicSize));

            if (prop.scroll != null)
                propSprite.scrollFactor.set(prop.scroll[0], prop.scroll[1]);

            if (prop.visible != null)
                propSprite.visible = prop.visible;

            if (prop.flipX != null)
                propSprite.flipX = prop.flipX;

            if (prop.flipY != null)
                propSprite.flipY = prop.flipY;

            if (prop.alpha != null)
                propSprite.alpha = prop.alpha;

            propSprite.updateHitbox();
            add(propSprite);
			propArray.push(propSprite);
		}
	}

	function startIntro()
	{
		if (!initialized)
		{
			var diamond:FlxGraphic = FlxGraphic.fromClass(GraphicTransTileDiamond);
			diamond.persist = true;
			diamond.destroyOnNoUse = false;

			FlxTransitionableState.defaultTransIn = new TransitionData(FADE, FlxColor.BLACK, 1, new FlxPoint(-1, 0), {asset: diamond, width: 32, height: 32},
				new FlxRect(-200, -200, FlxG.width * 1.42, FlxG.height * 4.2));
			FlxTransitionableState.defaultTransOut = new TransitionData(FADE, FlxColor.BLACK, 0.7, new FlxPoint(1, 0),
				{asset: diamond, width: 32, height: 32}, new FlxRect(-200, -200, FlxG.width * 1.42, FlxG.height * 4.2));

			transIn = FlxTransitionableState.defaultTransIn;
			transOut = FlxTransitionableState.defaultTransOut;

			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);

			FlxG.sound.music.fadeIn(4, 0, 0.7);
		}

		Conductor.changeBPM(150);
		persistentUpdate = true;

		credGroup = new FlxGroup();
		add(credGroup);
		textGroup = new FlxGroup();

		blackScreen = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		credGroup.add(blackScreen);

		credTextShit = new Alphabet(0, 0, "", true);
		credTextShit.screenCenter();

		credTextShit.visible = false;

		FlxTween.tween(credTextShit, {y: credTextShit.y + 20}, 2.9, {ease: FlxEase.quadInOut, type: PINGPONG});

		if (initialized)
			skipIntro();
		else
			initialized = true;

		transitioning = false;
	}

	function getIntroTextShit():Array<Array<String>>
	{
		var fullText:String = Assets.getText(Paths.txt('introText'));

		var firstArray:Array<String> = fullText.split('\n');
		var swagGoodArray:Array<Array<String>> = [];

		for (i in firstArray)
		{
			swagGoodArray.push(i.split('--'));
		}

		return swagGoodArray;
	}

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music != null)
			Conductor.songPosition = FlxG.sound.music.time;
		// FlxG.watch.addQuick('amp', FlxG.sound.music.amplitude);

		if (FlxG.keys.justPressed.F)
		{
			FlxG.fullscreen = !FlxG.fullscreen;
		}

		var pressedEnter:Bool = FlxG.keys.justPressed.ENTER;

		#if mobile
		for (touch in FlxG.touches.list)
		{
			if (touch.justPressed)
			{
				pressedEnter = true;
			}
		}
		#end

		var gamepad:FlxGamepad = FlxG.gamepads.lastActive;

		if (gamepad != null)
		{
			if (gamepad.justPressed.START)
				pressedEnter = true;

			#if switch
			if (gamepad.justPressed.B)
				pressedEnter = true;
			#end
		}

		if (pressedEnter && !transitioning && skippedIntro)
		{
			FlxG.camera.flash(FlxColor.WHITE, 1);
			FlxG.sound.play(Paths.sound('confirmMenu'), 0.7);
			for (prop in propArray) if (prop.animation.exists('press')) prop.animation.play('press', true);

			transitioning = true;
			// FlxG.sound.music.stop();

			new FlxTimer().start(2, function(tmr:FlxTimer)
			{

				FlxG.switchState(()->OutdatedSubState.leftState ? new MainMenuState() : new OutdatedSubState());

			});
			// FlxG.sound.play(Paths.music('titleShoot'), 0.7);
		}

		if (pressedEnter && !skippedIntro)
		{
			skipIntro();
		}

		super.update(elapsed);
	}

	function setIntroText(textArray:Array<String>)
	{
		for (i in 0...textArray.length)
		{
			var money:FlxText = new FlxText(0, 0, FlxG.width, textArray[i], 48);
			money.setFormat("Comic Sans MS Bold", 48, FlxColor.WHITE, CENTER);
			money.screenCenter(X);
			money.y += (i * 60) + 200;
			credGroup.add(money);
			textGroup.add(money);
		}
	}

	function deleteIntroText()
	{
		while (textGroup.members.length > 0)
		{
			credGroup.remove(textGroup.members[0], true);
			textGroup.remove(textGroup.members[0], true);
		}
	}

	var danced:Bool = false;

	override function beatHit()
	{
		super.beatHit();

		// play stupid beat animations
		for (prop in propArray) {
			if (prop.animation.exists('bump') && prop.animation.curAnim.name != 'press') prop.animation.play('bump', true);
			// this is some stupid shit
			if (prop.animation.exists('idle') && (prop.animation.curAnim.name != 'idle' && !prop.animation.curAnim.looped) && prop.animation.curAnim.name != 'press') prop.animation.play('idle', true);

			if (prop.animation.exists('danceLeft') && danced && prop.animation.curAnim.name != 'press') prop.animation.play('danceLeft', true);

			if (prop.animation.exists('danceRight') && !danced && prop.animation.curAnim.name != 'press') prop.animation.play('danceRight', true);
		}

		danced = !danced;

		var curText = titleData.introText[curBeat];
		if (curText != null && curText.beat != null) {
			deleteIntroText();
			if (curText.text != null) setIntroText(curText.text);
			if (curText.introTextCount != null && curText.introTextCount > 0) {
				var text:Array<String> = [];
				var i:Int = 0;
				while (i <= curText.introTextCount) {
					if (curWacky[i] != null)
						text.push(curWacky[i]);
					i++;
				}
			}
		}
		else skipIntro();
	}

	var skippedIntro:Bool = false;

	function skipIntro():Void
	{
		if (!skippedIntro)
		{
			addProps();
			FlxG.camera.flash(FlxColor.WHITE, 4);
			remove(credGroup);
			skippedIntro = true;
		}
	}
}

typedef TitleScreen = {
	var props:Array<SpriteDefs.PropData>;

	var introText:Array<IntroTextInfo>;
}

typedef IntroTextInfo = {
	var beat:Null<Int>;

	var text:Array<String>;

	var introTextCount:Null<Int>;
}