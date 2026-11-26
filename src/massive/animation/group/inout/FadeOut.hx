package massive.animation.group.inout;

import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationInOut;

/**
 * ...
 * @author Matse
 */
class FadeOut extends GroupAnimationInOut 
{
	private static var _POOL:Array<FadeOut> = new Array<FadeOut>();
	
	public static function fromPool(id:String):FadeOut
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new FadeOut(id);
	}
	
	public var alphaEnd:Float = 0.0;
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.alphaEnd = 0.0;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	override public function start(skipFirstDelay:Bool, startTime:Float = 0.0):Void 
	{
		super.start(skipFirstDelay, startTime);
		
		for (i in 0...this.numObjects)
		{
			this._animObjects[i].value1 = this._imgs[i].alpha;
			this._animObjects[i].value2 = this.alphaEnd - this._animObjects[i].value1;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].alpha = this.alphaEnd;
		}
	}
	
	override public function advanceTime(time:Float):Void 
	{
		super.advanceTime(time);
		
		var obj:AnimObject;
		var progress:Float;
		for (i in this._firstChar...this._lastChar)
		{
			obj = this._animObjects[i];
			obj.time += time;
			progress = obj.time / this.charDuration;
			if (progress < 1.0)
			{
				this._imgs[i].alpha = obj.value1 + obj.value2 * this._transition(progress);
			}
			else
			{
				this._imgs[i].alpha = this.alphaEnd;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:FadeOut = fromPool(this.id);
		
		anim.alphaEnd = this.alphaEnd;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.alphaEnd != null) this.alphaEnd = json.alphaEnd;
	}
	
	private function setFromPool(id:String):FadeOut
	{
		this.id = id;
		return this;
	}
	
}