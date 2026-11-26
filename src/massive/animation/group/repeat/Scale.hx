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
class Scale extends GroupAnimationRepeat 
{
	private static var _POOL:Array<Scale> = new Array<Scale>();
	
	public static function fromPool(id:String):Scale
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new Scale(id);
	}
	
	public var charDelay:Float = 0.0;
	public var scale:Float = 1.35;
	
	public function new(id:String) 
	{
		super(id);
		
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.0;
		this.scale = 1.35;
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
			obj.value1 = img.scale;
			obj.value2 = obj.value1 * this.scale;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this.numObjects)
		{
			this._imgs[i].scale = this._animObjects[i].value1;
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
					img.scale = obj.value2 + (obj.value1 - obj.value2) * progress;
				}
				else
				{
					img.scale = obj.value1 + (obj.value2 - obj.value1) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.scale = obj.value1;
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
					img.scale = obj.value2;
					if (this.reverse)
					{
						obj.reverse = true;
						obj.time -= this.duration + this.reverseDelay;
					}
					else
					{
						obj.complete = true;
					}
				}
			}
		}
	}
	
	public function clone():GroupAnimationRepeat
	{
		var anim:Scale = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		anim.scale = this.scale;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.scale != null) this.scale = json.scale;
	}
	
	private function setFromPool(id:String):Scale
	{
		this.id = id;
		return this;
	}
	
}