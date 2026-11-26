package massive.animation.group.repeat;

import massive.display.Img;
import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimationRepeat;
#if flash
import openfl.Vector;
#end

/**
 * ...
 * @author Matse
 */
class Color extends GroupAnimationRepeat 
{
	private static var _POOL:Array<Color> = new Array<Color>();
	
	public static function fromPool(id:String):Color
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new Color(id);
	}
	
	public var charDelay:Float = 0.0;
	public var color(get, set):Int;
	public var red:Float = 0.0;
	public var green:Float = 0.0;
	public var blue:Float = 0.0;
	
	private function get_color():Int
	{
		var r:Float = this.red > 1.0 ? 1.0 : this.red < 0.0 ? 0.0 : this.red;
		var g:Float = this.green > 1.0 ? 1.0 : this.green < 0.0 ? 0.0 : this.green;
		var b:Float = this.blue > 1.0 ? 1.0 : this.blue < 0.0 ? 0.0 : this.blue;
		return Std.int(r * 255) << 16 | Std.int(g * 255) << 8 | Std.int(b * 255);
	}
	private function set_color(value:Int):Int
	{
		this.red = (Std.int(value >> 16) & 0xFF) / 255.0;
        this.green = (Std.int(value >> 8) & 0xFF) / 255.0;
        this.blue = (value & 0xFF) / 255.0;
		return value;
	}
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.0;
		this.red = this.green = this.blue = 0.0;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function cancel():Void
	{
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			img.red = obj.value1;
			img.green = obj.value2;
			img.blue = obj.value3;
		}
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
			obj.value1 = img.red;
			obj.value2 = img.green;
			obj.value3 = img.blue;
			
			delay -= this.charDelay;
		}
	}
	
	public function skip():Void
	{
		var img:Img;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			
			img.red = this.red;
			img.green = this.green;
			img.blue = this.blue;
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
					img.red = this.red + (obj.value1 - this.red) * progress;
					img.green = this.green + (obj.value2 - this.green) * progress;
					img.blue = this.blue + (obj.value3 - this.blue) * progress;
				}
				else
				{
					img.red = obj.value1 + (this.red - obj.value1) * progress;
					img.green = obj.value2 + (this.green - obj.value2) * progress;
					img.blue = obj.value3 + (this.blue - obj.value3) * progress;
				}
			}
			else
			{
				if (obj.reverse)
				{
					img.red = obj.value1;
					img.green = obj.value2;
					img.blue = obj.value3;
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
					img.red = this.red;
					img.green = this.green;
					img.blue = this.blue;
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
		var anim:Color = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		anim.red = this.red;
		anim.green = this.green;
		anim.blue = this.blue;
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.color != null)
		{
			this.color = json.color;
		}
		else
		{
			if (json.red != null) this.red = json.red;
			if (json.green != null) this.green = json.green;
			if (json.blue != null) this.blue = json.blue;
		}
	}
	
	private function setFromPool(id:String):Color
	{
		this.id = id;
		return this;
	}
	
}