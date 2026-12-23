package modding.scripting;

import insanity.backend.types.Scripted;
import insanity.Module;
import flixel.FlxG;

class HModule extends Module {
    public override function startType(?environment:insanity.Environment, type:IInsanityType):IInsanityType {
		var type:IInsanityType = super.startType(environment, type);
		
		if (type is InsanityScriptedClass) {
			var cls:InsanityScriptedClass = cast type;
			
			cls.safe = true;
		}
		
		return type;
	}

	public override function setDefaults():Void {
		super.setDefaults();
        set('Type', Type);

		#if sys
		set('File', File);
		set('FileSystem', FileSystem);
		#end

		set('DaveSprite', dave.DaveSprite);

		set('FlxG', flixel.FlxG);
		set('FlxMath', flixel.math.FlxMath);
		set('FlxSprite', flixel.FlxSprite);
		set('FlxBackdrop', flixel.addons.display.FlxBackdrop);
		set('FlxText', flixel.text.FlxText);
		set('FlxCamera', flixel.FlxCamera);
		set('FlxTimer', flixel.util.FlxTimer);
		set('FlxTween', flixel.tweens.FlxTween);
		set('FlxEase', flixel.tweens.FlxEase);
		set('FlxColor', modding.scripting.HScript.CustomFlxColor);
		set('PlayState', PlayState);
		set('CoolUtil', CoolUtil);
		set('Paths', Paths);
		set('Conductor', Conductor);
		set('CharacterGroup', objects.CharacterGroup);
		set('Character', objects.Character);
		set('HealthIcon', objects.HealthIcon);
		set('Alphabet', objects.Alphabet);
		set('Note', objects.note.Note);
        set('StrumNote', objects.note.StrumNote);
		set('Settings', options.Flags.Settings);
		set('Stage', objects.Stage);

		set('Assets', modding.HAssets);

		#if (!flash && sys)
		set('FlxRuntimeShader', flixel.addons.display.FlxRuntimeShader);
		#end
		set('ShaderFilter', openfl.filters.ShaderFilter);
		set('StringTools', StringTools);

		set('game', FlxG.state);
	}

	public function set(name:String, whatItIs:Dynamic) {
		variables.set(name, whatItIs);
	}
}