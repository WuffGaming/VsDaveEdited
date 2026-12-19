package;

import Conductor.BPMChangeEvent;
import flixel.FlxG;
import flixel.addons.transition.FlxTransitionableState;
import flixel.math.FlxRect;
import flixel.util.FlxTimer;
import modding.scripting.HScriptPack;

class MusicBeatState extends FlxTransitionableState
{
	private var lastBeat:Float = 0;
	private var lastStep:Float = 0;

	private var curStep:Int = 0;
	private var curBeat:Int = 0;
	private var controls(get, never):Controls;

	public var globalPack:HScriptPack = new HScriptPack(Assets.readDirectory("assets/global/", ['.hx', '.hxc'], false), true);

	inline function get_controls():Controls
		return PlayerSettings.player1.controls;
	
	public function fancyOpenURL(schmancy:String)
	{
		#if linux
		Sys.command('/usr/bin/xdg-open', [schmancy, "&"]);
		#else
		FlxG.openURL(schmancy);
		#end
	}

	override function create() {
		globalPack.callScripts('preCreate');
		super.create();
		globalPack.callScripts('create');
		globalPack.callScripts('postCreate');
	}

	override function update(elapsed:Float)
	{
		//everyStep();
		var oldStep:Int = curStep;

		updateCurStep();
		updateBeat();

		if (oldStep != curStep && curStep > 0)
			stepHit();

		super.update(elapsed);
		globalPack.callScripts('update', [elapsed]);
		globalPack.callScripts('postUpdate', [elapsed]);
	}

	override function destroy() {
		FlxG.bitmap.clearUnused();
		super.destroy();
	}

	private function updateBeat():Void
	{
		curBeat = Math.floor(curStep / 4);
	}

	private function updateCurStep():Void
	{
		var lastChange:BPMChangeEvent = {
			stepTime: 0,
			songTime: 0,
			bpm: 0
		}
		for (i in 0...Conductor.bpmChangeMap.length)
		{
			if (Conductor.songPosition >= Conductor.bpmChangeMap[i].songTime)
				lastChange = Conductor.bpmChangeMap[i];
		}

		curStep = lastChange.stepTime + Math.floor((Conductor.songPosition - lastChange.songTime) / Conductor.stepCrochet);
	}

	public function stepHit():Void
	{
		globalPack.callScripts('stepHit', [curStep]);
		globalPack.setScripts('curStep', curStep);
		if (curStep % 4 == 0)
			beatHit();
		globalPack.callScripts('postStepHit', [curStep]);
	}

	public function beatHit():Void
	{
		globalPack.callScripts('beatHit', [curBeat]);
		globalPack.setScripts('curBeat', curBeat);
		globalPack.callScripts('postBeatHit', [curBeat]);
		//do literally nothing dumbass
	}
}
