package massive.text;

import massive.animation.group.GroupAnimationInOutSet;
import massive.text.internal.LinePart;
import massive.text.internal.TextPart;
import massive.text.internal.TextPartLayoutResult;
import massive.text.internal.TextPartPauseLayoutResult;
import openfl.errors.Error;

/**
 * ...
 * @author Matse
 */
class TextPartPause extends TextPart 
{
	private static var _POOL:Array<TextPartPause> = new Array<TextPartPause>();
	
	public static function fromPool():TextPartPause
	{
		return _POOL.length != 0 ? _POOL.pop() : new TextPartPause();
	}
	
	private function get_numChars():Int { return 0; }
	
	public function new() 
	{
		super();
		this.isPause = true;
		this.animationIn = GroupAnimationInOutSet.fromPool();
		this.animationIn.isContinuous = false;
		this.animationOut = GroupAnimationInOutSet.fromPool();
		this.animationOut.isContinuous = false;
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.animationIn = GroupAnimationInOutSet.fromPool();
		this.animationIn.isContinuous = false;
		this.animationOut = GroupAnimationInOutSet.fromPool();
		this.animationOut.isContinuous = false;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function getLinePart(style:FontStyle, fontScale:Float):LinePart
	{
		throw new Error("TextPartPause cannot create line part");
	}
	
	public function getResult(style:FontStyle):TextPartLayoutResult
	{
		return setResultAnimations(TextPartPauseLayoutResult.fromPool());
	}
	
}