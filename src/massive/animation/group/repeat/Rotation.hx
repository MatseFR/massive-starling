package massive.animation.group.repeat;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationRepeat;
import massive.util.MathUtils;
import openfl.Vector;

/**
 * ...
 * @author Matse
 */
class Rotation extends GroupAnimationRepeat 
{
	private static var _POOL:Array<Rotation> = new Array<Rotation>();
	
	public static function fromPool(id:String):Rotation
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new Rotation(id);
	}
	
	public var charDelay:Float = 0.0;
	public var degRotation(get, set):Float;
	public var degRotationReverse(get, set):Float;
	public var rotation:Float = Math.PI / 2.0;
	public var rotationReverse:Float = 0.0;
	
	private function get_degRotation():Float { return MathUtils.rad2deg(this.rotation); }
	private function set_degRotation(value:Float):Float
	{
		return this.rotation = MathUtils.deg2rad(value);
	}
	
	private function get_degRotationReverse():Float { return MathUtils.rad2deg(this.rotationReverse); }
	private function set_degRotationReverse(value:Float):Float
	{
		return this.rotationReverse = MathUtils.deg2rad(value);
	}
	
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
		this.rotation = Math.PI / 2.0;
		this.rotationReverse = 0.0;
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
			obj.value1 = obj.value4 = img.rotation;
			obj.value2 = img.rotation + this.rotation;
			obj.value3 = img.rotation + this.rotationReverse;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this.numObjects)
		{
			this._imgs[i].rotation = this._animObjects[i].value4;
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
				img.rotation = obj.value4;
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
					img.rotation = obj.value1 + (obj.value3 - obj.value1) * progress;
				}
				else
				{
					img.rotation = obj.value1 + (obj.value2 - obj.value1) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.rotation = obj.value1 = obj.value3;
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
					img.rotation = obj.value2;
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
							obj.value2 += this.rotation;
							//obj.value1 = obj.value4;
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
		var anim:Rotation = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		anim.rotation = this.rotation;
		anim.rotationReverse = this.rotationReverse;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.rotation != null)
		{
			this.rotation = json.rotation;
		}
		else if (json.degRotation != null)
		{
			this.degRotation = json.degRotation;
		}
		if (json.rotationReverse != null)
		{
			this.rotationReverse = json.rotationReverse;
		}
		else if (json.degRotationReverse != null)
		{
			this.degRotationReverse = json.degRotationReverse;
		}
	}
	
	private function setFromPool(id:String):Rotation
	{
		this.id = id;
		return this;
	}
	
}