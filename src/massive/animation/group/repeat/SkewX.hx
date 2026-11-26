package massive.animation.group.repeat;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationRepeat;
#if flash
import openfl.Vector;
#end
import massive.util.MathUtils;

/**
 * ...
 * @author Matse
 */
class SkewX extends GroupAnimationRepeat 
{
	private static var _POOL:Array<SkewX> = new Array<SkewX>();
	
	public static function fromPool(id:String):SkewX
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new SkewX(id);
	}
	
	public var charDelay:Float = 0.0;
	public var degSkew(get, set):Float;
	public var degSkewReverse(get, set):Float;
	public var skew:Float = 0.0;
	public var skewReverse:Float = Math.PI;
	
	private function get_degSkew():Float { return MathUtils.rad2deg(this.skew); }
	private function set_degSkew(value:Float):Float
	{
		return this.skew = MathUtils.deg2rad(value);
	}
	
	private function get_degSkewReverse():Float { return MathUtils.rad2deg(this.skewReverse); }
	private function set_degSkewReverse(value:Float):Float
	{
		return this.skewReverse = MathUtils.deg2rad(value);
	}
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.0;
		this.skew = 0.0;
		this.skewReverse = Math.PI;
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
			obj.value1 = obj.value4 = img.skewX;
			obj.value2 = this.skew;
			obj.value3 = this.skewReverse;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this.numObjects)
		{
			this._imgs[i].skewX = this._animObjects[i].value4;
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
				img.skewX = obj.value4;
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
					img.skewX = obj.value1 + (obj.value3 - obj.value1) * progress;
				}
				else
				{
					img.skewX = obj.value1 + (obj.value2 - obj.value1) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.skewX = obj.value1 = obj.value3;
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
					img.skewX = obj.value2;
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
							obj.value1 = obj.value2;
							obj.value2 += this.skew;
							//obj.value = obj.value4;
							//obj.step = 1;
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
		var anim:SkewX = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		
		anim.skew = this.skew;
		anim.skewReverse = this.skewReverse;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.skew != null)
		{
			this.skew = json.skew;
		}
		else if (json.degSkew != null)
		{
			this.degSkew = json.degSkew;
		}
		if (json.skewReverse != null)
		{
			this.skewReverse = json.skewReverse;
		}
		else if (json.degSkewReverse != null)
		{
			this.degSkewReverse = json.degSkewReverse;
		}
	}
	
	private function setFromPool(id:String):SkewX
	{
		this.id = id;
		return this;
	}
	
}