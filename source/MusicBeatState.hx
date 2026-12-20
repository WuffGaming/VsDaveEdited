package;

import Conductor.BPMChangeEvent;
import flixel.FlxG;
import flixel.addons.transition.FlxTransitionableState;
import flixel.math.FlxRect;
import flixel.util.FlxTimer;
import modding.scripting.HScriptPack;

class MusicBeatState extends FlxTransitionableState
{
	public var lastBeat:Float = 0;
	public var lastStep:Float = 0;

	public var curStep:Int = 0;
	public var curBeat:Int = 0;
	public var controls(get, never):Controls;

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
		super.create();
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
		GlobalScripts.globalPack.callScripts('stepHit', [curStep]);
		GlobalScripts.globalPack.setScripts('curStep', curStep);
		if (curStep % 4 == 0)
			beatHit();
		GlobalScripts.globalPack.callScripts('postStepHit', [curStep]);
	}

	public function beatHit():Void
	{
		GlobalScripts.globalPack.callScripts('beatHit', [curBeat]);
		GlobalScripts.globalPack.setScripts('curBeat', curBeat);
		GlobalScripts.globalPack.callScripts('postBeatHit', [curBeat]);
	}
}
