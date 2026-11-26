package massive.animation.group.repeat;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationRepeat;
import openfl.Vector;

/**
 * ...
 * @author Matse
 */
class ScaleY extends GroupAnimationRepeat 
{
	private static var _POOL:Array<ScaleY> = new Array<ScaleY>();
	
	public static function fromPool(id:String):ScaleY
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ScaleY(id);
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
			obj.value1 = obj.value4 = img.scaleY;
			obj.value2 = img.scaleY * this.scaleStart;
			obj.value3 = img.scaleY * this.scaleEnd;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this.numObjects)
		{
			this._imgs[i].scaleY = this._animObjects[i].value4;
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
					img.scaleY = obj.value1 + (obj.value3 - obj.value1) * progress;
				}
				else
				{
					img.scaleY = obj.value1 + (obj.value2 - obj.value1) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.scaleY = obj.value1 = obj.value3;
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
					img.scaleY = obj.value2;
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
		var anim:ScaleY = fromPool(this.id);
		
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
	
	private function setFromPool(id:String):ScaleY
	{
		this.id = id;
		return this;
	}
	
}