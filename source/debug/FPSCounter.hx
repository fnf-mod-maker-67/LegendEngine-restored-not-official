package debug;

import flixel.FlxG;
import openfl.text.TextField;
import openfl.display.Sprite;
import openfl.text.TextFormat;
import openfl.system.System;

/**
	The FPS class provides an easy-to-use monitor to display
	the current frame rate of an OpenFL project
**/
class FPSCounter extends Sprite
{
	/**
		The current frame rate, expressed using frames-per-second
	**/
	var textField:TextField;
	public var currentFPS(default, null):Int;

	/**
		The current memory usage (WARNING: this is NOT your total program memory usage, rather it shows the garbage collector memory)
	**/
	public var memoryMegas(get, never):Float;

	@:noCompletion private var times:Array<Float>;

	public function new(x:Float = 10, y:Float = 10, color:Int = 0x000000)
	{
		super();

		textField = new TextField();

		this.x = x;
		this.y = y;

		currentFPS = 0;
		textField.selectable = false;
		mouseEnabled = false;
		textField.defaultTextFormat = new TextFormat("_sans", 14, color);
		textField.autoSize = LEFT;
		textField.multiline = true;
		textField.text = "FPS: ";
		
		addChild(textField);

		times = [];
	}

	var deltaTimeout:Float = 0.0;

	// Event Handlers
	private override function __enterFrame(deltaTime:Float):Void
	{
		final now:Float = haxe.Timer.stamp() * 1000;
		times.push(now);
		while (times[0] < now - 1000) times.shift();
		// prevents the overlay from updating every frame, why would you need to anyways @crowplexus
		if (deltaTimeout < 50) {
			deltaTimeout += deltaTime;
			return;
		}

		currentFPS = times.length < FlxG.updateFramerate ? times.length : FlxG.updateFramerate;		
		updateText();
		updateBackground();
		deltaTimeout = 0.0;
	}

	function updateBackground():Void
	{
		graphics.clear();
		graphics.beginFill(0x000000, 0.5);
		graphics.drawRect(-6, -3, width + 12, height + 6);
		graphics.endFill();
	}

	public dynamic function updateText():Void { // so people can override it in hscript
		textField.text = 'FNF Battle cats : legend begins (${states.MainMenuState.psychEngineVersion})'
		+ '\nFPS: ${currentFPS}'
		+ '\nMemory: ${flixel.util.FlxStringUtil.formatBytes(memoryMegas)}';

		textField.textColor = 0xFFFFFFFF;
		if (currentFPS < FlxG.drawFramerate * 0.5)
			textField.textColor = 0xFFFF0000;
	}

	inline function get_memoryMegas():Float
		return cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE);
}
