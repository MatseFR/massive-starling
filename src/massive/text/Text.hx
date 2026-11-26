package massive.text;
import massive.animation.group.GroupAnimationInOutSet;
import massive.animation.group.GroupAnimationRepeatSet;
import massive.text.internal.TextPart;

/**
 * ...
 * @author Matse
 */
class Text 
{
	private static var _POOL:Array<Text> = new Array<Text>();
	
	public static function fromPool(format:TextFormat = null, options:TextOptions = null):Text
	{
		if (_POOL.length != 0) return _POOL.pop().setFromPool(format, options);
		return new Text(format, options);
	}
	
	public var animation(get, set):GroupAnimationInOutSet;
	public var animationIn(get, set):GroupAnimationInOutSet;
	public var animationOut(get, set):GroupAnimationInOutSet;
	public var format(get, set):TextFormat;
	public var numChars(get, never):Int;
	public var numParts(get, never):Int;
	public var options(get, set):TextOptions;
	public var parts(default, null):Array<TextPart> = new Array<TextPart>();
	
	private var _animation:GroupAnimationInOutSet;
	private function get_animation():GroupAnimationInOutSet { return this._animation; }
	private function set_animation(value:GroupAnimationInOutSet):GroupAnimationInOutSet
	{
		return this._animation = value;
	}
	
	private var _animationIn:GroupAnimationInOutSet;
	private function get_animationIn():GroupAnimationInOutSet { return this._animationIn; }
	private function set_animationIn(value:GroupAnimationInOutSet):GroupAnimationInOutSet
	{
		return this._animationIn = value;
	}
	
	private var _animationOut:GroupAnimationInOutSet;
	private function get_animationOut():GroupAnimationInOutSet { return this._animationOut; }
	private function set_animationOut(value:GroupAnimationInOutSet):GroupAnimationInOutSet
	{
		return this._animationOut = value;
	}
	
	private var _format:TextFormat = new TextFormat();
	private function get_format():TextFormat { return this._format; }
	private function set_format(value:TextFormat):TextFormat
	{
		if (value == null) 
		{
			this._format.clear();
			return value;
		}
		this._format.copyFrom(value);
		return this._format;
	}
	
	private function get_numChars():Int
	{
		var count:Int = 0;
		for (i in 0...this.parts.length)
		{
			count += this.parts[i].numChars;
		}
		return count;
	}
	
	private function get_numParts():Int { return this.parts.length; }
	
	private var _options:TextOptions = new TextOptions();
	private function get_options():TextOptions { return this._options; }
	private function set_options(value:TextOptions):TextOptions
	{
		if (value == null)
		{
			this._options.clear();
			return value;
		}
		this._options.copyFrom(value);
		return this._options;
	}
	
	public function new(format:TextFormat = null, options:TextOptions = null) 
	{
		this.format = format;
		this.options = options;
	}
	
	public function clear():Void
	{
		for (i in 0...this.parts.length)
		{
			this.parts[i].pool();
		}
		this.parts.resize(0);
		
		if (this._animation != null)
		{
			this._animation.pool();
			this._animation = null;
		}
		
		if (this._animationIn != null)
		{
			this._animationIn.pool();
			this._animationIn = null;
		}
		
		if (this._animationOut != null)
		{
			this._animationOut.pool();
			this._animationOut = null;
		}
		
		this._format.clear();
		this._options.clear();
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	private function setFromPool(format:TextFormat, options:TextOptions):Text
	{
		this.format = format;
		this.options = options;
		return this;
	}
	
	public function addPart(part:TextPart):Void
	{
		if (this.parts.length == 0)
		{
			part.format = this._format;
		}
		else
		{
			part.format = this.parts[this.parts.length - 1].format;
		}
		this.parts[this.parts.length] = part;
	}
	
	public function getPartAt(index:Int):TextPart
	{
		return this.parts[index];
	}
	
	public function setDefaults(format:TextFormat, animationEnabled:Bool, animationIn:GroupAnimationInOutSet, animationOut:GroupAnimationInOutSet, animation:GroupAnimationRepeatSet):Void
	{
		var count:Int = this.parts.length;
		if (count != 0)
		{
			var prevPart:TextPart = this.parts[0];
			if (animationEnabled)
			{
				prevPart.setDefaults(null, format, null, animationIn, null, animationOut, null, animation);
			}
			else
			{
				prevPart.setDefaults(null, format);
			}
			if (animationIn == null) animationIn = prevPart.animationIn;
			if (animationOut == null) animationOut = prevPart.animationOut;
			for (i in 1...count)
			{
				if (this.parts[i].isPause) continue;
				if (animationEnabled)
				{
					this.parts[i].setDefaults(prevPart.format, format, prevPart.animationIn, animationIn, prevPart.animationOut, animationOut, prevPart.animation, animation);
				}
				else
				{
					this.parts[i].setDefaults(prevPart.format, format);
				}
				prevPart = this.parts[i];
			}
		}
	}
	
}