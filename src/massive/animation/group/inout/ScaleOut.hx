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
class ScaleOut extends GroupAnimationInOut 
{
	private static var _POOL:Array<ScaleOut> = new Array<ScaleOut>();
	
	public static function fromPool(id:String):ScaleOut
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ScaleOut(id);
	}
	
	public var scaleEnd:Float = 0.0;
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.scaleEnd = 0.0;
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
			// store final scale
			this._animObjects[i].value1 = this._imgs[i].scale * this.scaleEnd;
		}
	}
	
	override public function start(skipFirstDelay:Bool, startTime:Float = 0.0):Void 
	{
		super.start(skipFirstDelay, startTime);
		
		for (i in 0...this.numObjects)
		{
			// store starting scale
			this._animObjects[i].value2 = this._imgs[i].scale;
			// store scale diff
			this._animObjects[i].value3 = this._animObjects[i].value1 - this._animObjects[i].value2;
		}
	}
	
	override public function skip():Void
	{
		super.skip();
		
		for (i in 0...this.numObjects)
		{
			this._imgs[i].scale = this._animObjects[i].value1;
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
				this._imgs[i].scale = obj.value2 + obj.value3 * this._transition(progress);
			}
			else
			{
				this._imgs[i].scale = obj.value1;
				++this._firstChar;
			}
		}
		
		if (this._firstChar == this.numObjects) complete();
	}
	
	public function clone():GroupAnimationInOut
	{
		var anim:ScaleOut = fromPool(this.id);
		
		anim.scaleEnd = this.scaleEnd;
		
		super.cloneTo(anim);
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.scaleEnd != null) this.scaleEnd = json.scaleEnd;
	}
	
	private function setFromPool(id:String):ScaleOut
	{
		this.id = id;
		return this;
	}
	
}