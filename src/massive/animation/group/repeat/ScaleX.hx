package massive.animation.group.repeat;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationRepeat;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class ScaleX extends GroupAnimationRepeat 
{
	private static var _POOL:Array<ScaleX> = new Array<ScaleX>();
	
	public static function fromPool(id:String):ScaleX
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ScaleX(id);
	}
	
	public var charDelay:Float = 0.0;
	
	public var scaleStart:Float = 1.25;
	public var scaleEnd:Float = 0.75;
	
	public function new(id:String) 
	{
		super(id);	
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.0;
		
		this.scaleStart = 1.25;
		this.scaleEnd = 0.75;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	#if flash
	override public function init(imgs:Vector<Img>):Void
	#else
	override public function init(imgs:Array<Img>):Void
	#end
	{
		super.init(imgs);
		
		var delay:Float = -this.delay;
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			obj.time = delay;
			obj.value1 = obj.value4 = img.scaleX;
			obj.value2 = img.scaleX * this.scaleStart;
			obj.value3 = img.scaleX * this.scaleEnd;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this.numObjects)
		{
			this._imgs[i].scaleX = this._animObjects[i].value4;
		}
	}
	
	public function advanceTime(time:Float):Void
	{
		var img:Img;
		var obj:AnimObject;
		var progress:Float;
		for (i in 0...this.numObjects)
		{
			obj = this._animObjects[i];
			if (obj.complete) continue;
			obj.time += time;
			if (obj.time <= 0.0) continue;
			
			img = this._imgs[i];
			
			if (obj.step == 1)
			{
				img.scaleX = obj.value4;
				obj.step = 0;
			}
			
			if (obj.reverse)
			{
				progress = this._transitionReverse(obj.time / this.durationReverse);
			}
			else
			{
				progress = this._transition(obj.time / this.duration);
			}
			
			if (progress < 1.0)
			{
				if (obj.reverse)
				{
					img.scaleX = obj.value1 + (obj.value3 - obj.value1) * progress;
				}
				else
				{
					img.scaleX = obj.value1 + (obj.value2 - obj.value1) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.scaleX = obj.value1 = obj.value3;
					if (this.numRepeats == 0 || obj.repeats < this.numRepeats)
					{
						++obj.repeats;
						obj.reverse = false;
						obj.time -= this.durationReverse + this.repeatDelay;
					}
					else
					{
						obj.complete = true;
					}
				}
				else
				{
					img.scaleX = obj.value2;
					if (this.reverse)
					{
						obj.value1 = obj.value2;
						obj.reverse = true;
						obj.time -= this.duration + this.reverseDelay;
					}
					else
					{
						if (this.numRepeats == 0 || obj.repeats < this.numRepeats)
						{
							++obj.repeats;
							obj.value1 = obj.value4;
							obj.step = 1;
							obj.time -= this.duration + this.repeatDelay;
						}
						else
						{
							obj.complete = true;
						}
					}
				}
			}
		}
	}
	
	public function clone():GroupAnimationRepeat
	{
		var anim:ScaleX = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		
		anim.scaleStart = this.scaleStart;
		anim.scaleEnd = this.scaleEnd;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.scaleStart != null) this.scaleStart = json.scaleStart;
		if (json.scaleEnd != null) this.scaleEnd = json.scaleEnd;
	}
	
	private function setFromPool(id:String):ScaleX
	{
		this.id = id;
		return this;
	}
	
}