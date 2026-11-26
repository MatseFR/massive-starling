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
class Shake extends GroupAnimationRepeat 
{
	private static var _POOL:Array<Shake> = new Array<Shake>();
	
	public static function fromPool(id:String):Shake
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new Shake(id);
	}
	
	public var charDelay:Float = 0.0;
	public var angleStart:Float = Math.NaN;
	public var angleVariation(get, set):Float;
	public var radius:Float = 5.0;
	public var radiusStart:Float = 0.0;
	
	private var _angleVariation:Float = Math.PI / 3.0;
	private function get_angleVariation():Float { return this._angleVariation; }
	private function set_angleVariation(value:Float):Float
	{
		this._angleInvert = Math.PI - (value / 2.0);
		return this._angleVariation = value;
	}
	
	private var _angleInvert:Float = Math.PI - Math.PI / 6.0;
	private var _radiusDiff:Float;
	private var _radiusDiffReverse:Float;
	
	public function new(id:String) 
	{
		super(id);
		this.reverse = true;
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.reverse = true;
		
		this.charDelay = 0.0;
		this.angleStart = Math.NaN;
		this.angleVariation = Math.PI / 3.0;
		this.radius = 3.0;
		this.radiusStart = 0.0;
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
		
		this._radiusDiff = this.radius - this.radiusStart;
		this._radiusDiffReverse = this.radiusStart - this.radius;
		
		var delay:Float = -this.delay;
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			obj.time = delay;
			obj.value1 = img.x;
			obj.value2 = img.y;
			obj.value3 = this.radiusStart;
			
			if (this.angleStart != this.angleStart)
			{
				obj.value4 = Math.random() * Math.PI * 2.0;
			}
			else
			{
				obj.value4 = this.angleStart;
			}
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			img.x = obj.value1;
			img.y = obj.value2;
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
			if (obj.step == 0)
			{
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
						obj.value3 = this.radius + this._radiusDiffReverse * progress;
					}
					else
					{
						obj.value3 = this.radiusStart + this._radiusDiff * progress;
					}
				}
				else
				{
					if (obj.reverse)
					{
						img.x = obj.value1;
						img.y = obj.value2;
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
						continue;
					}
					else
					{
						obj.value3 = this.radius;
						if (this.reverse)
						{
							obj.step = 1;
							obj.reverse = true;
							obj.time -= this.duration;// + this.reverseDelay;
						}
						else
						{
							obj.complete = true;
						}
					}
				}
			}
			else
			{
				if (obj.time >= this.reverseDelay)
				{
					obj.step = 0;
					obj.time -= this.reverseDelay;
				}
			}
			
			img.x = obj.value1 + Math.cos(obj.value4) * obj.value3;
			img.y = obj.value2 + Math.sin(obj.value4) * obj.value3;
			
			obj.value4 += this._angleInvert + Math.random() * this._angleVariation;
		}
	}
	
	public function clone():GroupAnimationRepeat
	{
		var anim:Shake = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		anim.angleStart = this.angleStart;
		anim.angleVariation = this._angleVariation;
		anim.radius = this.radius;
		anim.radiusStart = this.radiusStart;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.angleStart != null) this.angleStart = json.angleStart;
		if (json.angleVariation != null) this.angleVariation = json.angleVariation;
		if (json.radius != null) this.radius = json.radius;
		if (json.radiusStart != null) this.radiusStart = json.radiusStart;
	}
	
	private function setFromPool(id:String):Shake
	{
		this.id = id;
		return this;
	}
	
}