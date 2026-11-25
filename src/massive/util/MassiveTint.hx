package massive.util;

/**
 * ...
 * @author Matse
 */
class MassiveTint 
{
	static private var _POOL:Array<MassiveTint> = new Array<MassiveTint>();
	
	static public function fromPool(red:Float = 0.0, green:Float = 0.0, blue:Float = 0.0, alpha:Float = 0.0, changeCallback:MassiveTint->Void = null):MassiveTint
	{
		if (_POOL.length != 0) return _POOL.pop().setFromPool(red, green, blue, alpha, changeCallback);
		return new MassiveTint(red, green, blue, alpha, changeCallback);
	}
	
	/**
	   optional function to call when a value changes
	**/
	public var changeCallback:MassiveTint->Void;
	/**
	   
	**/
	public var color(get, set):Int;
	/**
	   amount of red tinting, from -1.0 to 1.0
	**/
	public var red(get, set):Float;
	/**
	   Fast read access to red value
	**/
	public var redValue(default, null):Float;
	/**
	   amount of green tinting, from -1.0 to 1.0
	**/
	public var green(get, set):Float;
	/**
	   Fast read access to green value
	**/
	public var greenValue(default, null):Float;
	/**
	   amount of blue tinting, from -1.0 to 1.0
	**/
	public var blue(get, set):Float;
	/**
	   Fast read access to blue value
	**/
	public var blueValue(default, null):Float;
	/**
	   transparency, from 0.0 to 1.0
	**/
	public var alpha(get, set):Float;
	/**
	   Fast read access to alpha value
	**/
	public var alphaValue(default, null):Float;
	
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
	
	private function get_red():Float { return this.redValue; }
	private function set_red(value:Float):Float
	{
		if (this.redValue == value) return value;
		this.redValue = value;
		if (this.changeCallback != null) changeCallback(this);
		return this.redValue;
	}
	
	private function get_green():Float { return this.greenValue; }
	private function set_green(value:Float):Float
	{
		if (this.greenValue == value) return value;
		this.greenValue = value;
		if (this.changeCallback != null) changeCallback(this);
		return this.greenValue;
	}
	
	private function get_blue():Float { return this.blueValue; }
	private function set_blue(value:Float):Float
	{
		if (this.blueValue == value) return value;
		this.blueValue = value;
		if (this.changeCallback != null) changeCallback(this);
		return this.blueValue;
	}
	
	private function get_alpha():Float { return this.alphaValue; }
	private function set_alpha(value:Float):Float
	{
		if (this.alphaValue == value) return value;
		this.alphaValue = value;
		if (this.changeCallback != null) changeCallback(this);
		return this.alphaValue;
	}
	
	public function new(red:Float = 0.0, green:Float = 0.0, blue:Float = 0.0, alpha:Float = 0.0, changeCallback:MassiveTint->Void = null) 
	{
		this.redValue = red;
		this.greenValue = green;
		this.blueValue = blue;
		this.alphaValue = alpha;
		this.changeCallback = changeCallback;
	}
	
	public function clear():Void
	{
		clearValues();
		this.changeCallback = null;
	}
	
	public function clearValues():Void
	{
		this.redValue = this.greenValue = this.blueValue = this.alphaValue = 0.0;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function setTo(red:Float, green:Float, blue:Float, alpha:Float, changeCallback:MassiveTint->Void = null):Void
	{
		this.redValue = red;
		this.greenValue = green;
		this.blueValue = blue;
		this.alphaValue = alpha;
		this.changeCallback = changeCallback;
	}
	
	private function setFromPool(red:Float, green:Float, blue:Float, alpha:Float, changeCallback:MassiveTint->Void):MassiveTint
	{
		setTo(red, green, blue, alpha, changeCallback);
		return this;
	}
	
	public function clone(toTint:MassiveTint = null):MassiveTint
	{
		if (toTint == null)
		{
			toTint = fromPool(this.redValue, this.greenValue, this.blueValue, this.alphaValue);
		}
		else
		{
			toTint.copyFrom(this);
		}
		return toTint;
	}
	
	public function copyFrom(tint:MassiveTint):Void
	{
		this.redValue = tint.redValue;
		this.greenValue = tint.greenValue;
		this.blueValue = tint.blueValue;
		this.alphaValue = tint.alphaValue;
	}
	
	public function hasColor():Bool
	{
		return this.redValue != 0.0 || this.greenValue != 0.0 || this.blueValue != 0.0;
	}
	
	public function hasColorDifferentThan(value:Float):Bool
	{
		return this.redValue != value || this.greenValue != value || this.blueValue != value;
	}
	
	public function hasValue():Bool
	{
		return this.redValue != 0.0 || this.greenValue != 0.0 || this.blueValue != 0.0 || this.alphaValue != 0.0;
	}
	
	public function hasValueDifferentThan(value:Float):Bool
	{
		return this.redValue != value || this.greenValue != value || this.blueValue != value || this.alphaValue != value;
	}
	
	public function isSameAs(tint:MassiveTint):Bool
	{
		return this.redValue == tint.red && this.greenValue == tint.green && this.blueValue == tint.blue && this.alphaValue == tint.alpha;
	}
	
	public function isSameColorAs(tint:MassiveTint):Bool
	{
		return this.redValue == tint.red && this.greenValue == tint.green && this.blueValue == tint.blue;
	}
	
	public function fromJson(json:Dynamic):Void
	{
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
		if (json.alpha != null) this.alpha = json.alpha;
	}
	
	public function toJson(json:Dynamic = null):Dynamic
	{
		if (json == null) json = {};
		
		if (this.redValue >= 0.0 && this.redValue <= 1.0 && this.greenValue >= 0.0 && this.greenValue <= 1.0 && this.blueValue >= 0.0 && this.blueValue <= 1.0)
		{
			json.color = this.color;
		}
		else
		{
			json.red = this.redValue;
			json.green = this.greenValue;
			json.blue = this.blueValue;
		}
		json.alpha = this.alphaValue;
		
		return json;
	}
	
}