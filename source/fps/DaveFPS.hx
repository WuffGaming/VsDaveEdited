package fps;

import haxe.Timer;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFormat;
#if gl_stats
import openfl.display._internal.stats.Context3DStats;
import openfl.display._internal.stats.DrawCallContext;
#end

import flixel.util.FlxStringUtil;
import openfl.filters.GlowFilter;

import fps.memory.Memory;

// this is just a sylish openfl.display.FPS with a memory counter
class DaveFPS extends TextField {
	public var currentFPS(default, null):Int;

	@:noCompletion private var cacheCount:Int;
	@:noCompletion private var currentTime:Float;
	@:noCompletion private var times:Array<Float>;
	@:noCompletion private var lastText:String = null;

	public function new(x:Float = 10, y:Float = 10, color:Int = 0x000000)
	{
		super();

		this.x = x;
		this.y = y;
        width = 1280;
        height = 100;

		currentFPS = 0;
        wordWrap = false;
        multiline = true;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("Comic Sans MS Bold", 12, color);
        //filters = [new GlowFilter(0x000000, 0.5, 2, 2, 2, 1)]; // makes it stand out
        autoSize = NONE;
		text = "FPS: ";

		cacheCount = 0;
		currentTime = 0;
		times = [];
	}

	// Event Handlers

	@:noCompletion private override function __enterFrame(deltaTime:Float):Void
	{
		currentTime += deltaTime;
		times.push(currentTime);

		while (times[0] < currentTime - 1000)
		{
			times.shift();
		}

		var currentCount = times.length;
		currentFPS = Math.round((currentCount + cacheCount) / 2);

		if (currentCount != cacheCount)
		{
			var newText = "FPS: " + currentFPS;

            newText += "\nGC MEM: " + FlxStringUtil.formatBytes(getGcMemory());

            #if cpp
            newText += "\nTask MEM: " + FlxStringUtil.formatBytes(getTaskMemory());
            #end

			#if (gl_stats && !disable_cffi && (!html5 || !canvas))
			newText += "\ntotalDC: " + Context3DStats.totalDrawCalls();
			newText += "\nstageDC: " + Context3DStats.contextDrawCalls(DrawCallContext.STAGE);
			newText += "\nstage3DDC: " + Context3DStats.contextDrawCalls(DrawCallContext.STAGE3D);
			#end

			if (newText != lastText)
			{
				text = newText;
				lastText = newText;
			}
		}

		cacheCount = currentCount;
	}

    inline function getTaskMemory():Float {
        #if cpp
        return Memory.getCurrentUsage();
        #else
        return 0.0;
        #end
    }

    inline function getGcMemory():Float {
		#if cpp
		return cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE);
		#elseif hl
		return hl.Gc.stats().currentMemory;
		#else
		return (cast openfl.system.System.totalMemoryNumber : UInt);
		#end
	}
}