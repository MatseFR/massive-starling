package massive.animation.group.inout;

import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationInOut;

/**
 * ...
 * @author Matse
 */
class XMoveOut extends GroupAnimationInOut 
{
	private static var _POOL:Array<XMoveOut> = new Array<XMoveOut>();
	
	public static function fromPool(id:String):XMoveOut
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new XMoveOut(id);
	}
	
	public var x:Float = 10.0;
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.x = 10.0;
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
			this._animObjects[i].value1 = this._imgs[i].x;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].x = this._animObjects[i].value1 + this.x;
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
				this._imgs[i].x = obj.value1 + this.x * this._transition(progress);
			}
			else
			{
				this._imgs[i].x = obj.value1 + this.x;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:XMoveOut = fromPool(this.id);
		
		anim.x = this.x;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.x != null) this.x = json.x;
	}
	
	private function setFromPool(id:String):XMoveOut
	{
		this.id = id;
		return this;
	}
	
}