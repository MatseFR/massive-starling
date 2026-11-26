package massive.animation.group.repeat;

import massive.display.Img;
import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationRepeat;
import openfl.Vector;

/**
 * ...
 * @author Matse
 */
class ShakeGroup extends GroupAnimationRepeat 
{
	private static var _POOL:Array<ShakeGroup> = new Array<ShakeGroup>();
	
	public static function fromPool(id:String):ShakeGroup
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ShakeGroup(id);
	}
	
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
	
	private var _angle:Float;
    private var _angleInvert:Float = Math.PI - Math.PI / 6.0;
	private var _progress:Float;
	private var _radiusCurrent:Float;
	private var _repeatCount:Int;
	private var _reversed:Bool;
	private var _time:Float;
	private var _wait:Bool;
	private var _xOffset:Float;
	private var _yOffset:Float;
	
	public function new(id:String) 
	{
		super(id);
		this.reverse = true;
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.reverse = true;
		
		this.angleStart = Math.NaN;
		this.angleVariation = Math.PI / 3.0;
		this.radius = 5.0;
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
		
		this._repeatCount = 0;
		this._reversed = false;
		this._wait = false;
		this._time = -this.delay;
		
		if (this.angleStart != this.angleStart)
		{
			this._angle = Math.random() * Math.PI * 2.0;
		}
		else
		{
			this._angle = this.angleStart;
		}
		
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			obj.value1 = img.x;
			obj.value2 = img.y;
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
		if (this.isComplete) return;
		
		this._time += time;
		if (this._time <= 0.0) return;
		
		var img:Img;
		var obj:AnimObject;
		
		
		if (this._reversed)
		{
			this._progress = 1.0 - this._transitionReverse(this._time / this.durationReverse);
			if (this._progress <= 0.0)
			{
				this._progress = 0.0;
				this._reversed = false;
				this._time -= this.durationReverse + this.repeatDelay;
			}
		}
		else if (!this._wait)
		{
			this._progress = this._transition(this._time / this.duration);
			if (this._progress >= 1.0)
			{
				this._progress = 1.0;
				if (this.reverse)
				{
					this._time -= this.duration;
					this._wait = true;
				}
			}
		}
		else
		{
			
			if (this._time >= this.reverseDelay)
			{
				this._wait = false;
				this._reversed = true;
				this._time -= this.reverseDelay;
			}
		}
		
		this._radiusCurrent = this.radiusStart + (this.radius - this.radiusStart) * this._progress;
		
		this._xOffset = Math.cos(this._angle) * this._radiusCurrent;
		this._yOffset = Math.sin(this._angle) * this._radiusCurrent;
		
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			img.x = obj.value1 + this._xOffset;
			img.y = obj.value2 + this._yOffset;
		}
		
		
		this._angle += this._angleInvert + Math.random() * this._angleVariation;
	}
	
	public function clone():GroupAnimationRepeat
	{
		var anim:ShakeGroup = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.angleStart = this.angleStart;
		anim.angleVariation = this.angleVariation;
		anim.radius = this.radius;
		anim.radiusStart = this.radiusStart;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.angleStart != null) this.angleStart = json.angleStart;
		if (json.angleVariation != null) this.angleVariation = json.angleVariation;
		if (json.radius != null) this.radius = json.radius;
		if (json.radiusStart != null) this.radiusStart = json.radiusStart;
	}
	
	private function setFromPool(id:String):ShakeGroup
	{
		this.id = id;
		return this;
	}
	
}