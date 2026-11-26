package massive.animation.group.inout;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationInOut;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class XMoveIn extends GroupAnimationInOut 
{
	private static var _POOL:Array<XMoveIn> = new Array<XMoveIn>();
	
	public static function fromPool(id:String):XMoveIn
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new XMoveIn(id);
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
	
	#if flash
	override public function init(imgs:Vector<Img>, isClips:Bool):Void
	#else
	override public function init(imgs:Array<Img>, isClips:Bool):Void
	#end
	{
		super.init(imgs, isClips);
		
		for (i in 0...this.numObjects)
		{
			this._animObjects[i].value1 = this._imgs[i].x;
			this._imgs[i].x += this.x;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].x = this._animObjects[i].value1;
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
				this._imgs[i].x = obj.value1 + this.x * (1.0 - this._transition(progress));
			}
			else
			{
				this._imgs[i].x = obj.value1;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:XMoveIn = fromPool(this.id);
		
		anim.x = this.x;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.x != null) this.x = json.x;
	}
	
	private function setFromPool(id:String):XMoveIn
	{
		this.id = id;
		return this;
	}
	
}