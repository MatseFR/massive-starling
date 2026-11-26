package massive.animation.group.inout;

import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationInOut;

/**
 * ...
 * @author Matse
 */
class YMoveOut extends GroupAnimationInOut 
{
	private static var _POOL:Array<YMoveOut> = new Array<YMoveOut>();
	
	public static function fromPool(id:String):YMoveOut
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new YMoveOut(id);
	}
	
	public var y:Float = -10.0;
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.y = -10.0;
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
			this._animObjects[i].value1 = this._imgs[i].y;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].y = this._animObjects[i].value1 + this.y;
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
			progress = obj.time / charDuration;
			if (progress < 1.0)
			{
				this._imgs[i].y = obj.value1 + this.y * this._transition(progress);
			}
			else
			{
				this._imgs[i].y = obj.value1 + this.y;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:YMoveOut = fromPool(this.id);
		
		anim.y = this.y;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.y != null) this.y = json.y;
	}
	
	private function setFromPool(id:String):YMoveOut
	{
		this.id = id;
		return this;
	}
	
	
}