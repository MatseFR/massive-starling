package massive.text.internal;
import massive.text.FontStyle;
import massive.animation.group.GroupAnimationInOutSet;
import massive.animation.group.GroupAnimationRepeatSet;

/**
 * ...
 * @author Matse
 */
abstract class TextPart 
{
	public var animation:GroupAnimationRepeatSet;
	public var animationData(get, set):Dynamic;
	public var animationParams(get, set):Dynamic;
	public var animationIn:GroupAnimationInOutSet;
	public var animationInData(get, set):Dynamic;
	public var animationInParams(get, set):Dynamic;
	public var animationOut:GroupAnimationInOutSet;
	public var animationOutData(get, set):Dynamic;
	public var animationOutParams(get, set):Dynamic;
	public var format(get, set):TextFormat;
	public var formatData(get, set):Dynamic;
	public var isClip(default, null):Bool;
	public var isImg(default, null):Bool;
	public var isPause(default, null):Bool;
	public var isText(default, null):Bool;
	public var numChars(get, never):Int;
	public var useDefaultAnimation:Bool;
	public var useDefaultAnimationIn:Bool;
	public var useDefaultAnimationOut:Bool;
	public var useDefaultFormat:Bool;
	
	private var _animationData:Dynamic;
	private function get_animationData():Dynamic { return this._animationData; }
	private function set_animationData(value:Dynamic):Dynamic
	{
		if (value != null)
		{
			if (this.animation == null)
			{
				this.animation = GroupAnimationRepeatSet.fromPool();
			}
			else
			{
				this.animation.clear();
			}
			this.animation.fromJson(value);
			if (this._animationParams != null) this.animation.loadJsonParams(this._animationParams);
		}
		
		return this._animationData = value;
	}
	
	private var _animationParams:Dynamic;
	private function get_animationParams():Dynamic { return this._animationParams; }
	private function set_animationParams(value:Dynamic):Dynamic
	{
		if (value != null && this.animation != null)
		{
			this.animation.loadJsonParams(value);
		}
		return this._animationParams = value;
	}
	
	private var _animationInData:Dynamic;
	private function get_animationInData():Dynamic { return this._animationInData; }
	private function set_animationInData(value:Dynamic):Dynamic
	{
		if (value != null)
		{
			if (this.animationIn == null)
			{
				this.animationIn = GroupAnimationInOutSet.fromPool();
			}
			else
			{
				this.animationIn.clear();
			}
			this.animationIn.fromJson(value);
			if (this._animationInParams != null) this.animationIn.loadJsonParams(this._animationInParams);
		}
		
		return this._animationInData = value;
	}
	
	private var _animationInParams:Dynamic;
	private function get_animationInParams():Dynamic { return this._animationInParams; }
	private function set_animationInParams(value:Dynamic):Dynamic
	{
		if (value != null && this.animationIn != null)
		{
			this.animationIn.loadJsonParams(value);
		}
		return this._animationInParams = value;
	}
	
	private var _animationOutData:Dynamic;
	private function get_animationOutData():Dynamic { return this._animationOutData; }
	private function set_animationOutData(value:Dynamic):Dynamic
	{
		if (value != null)
		{
			if (this.animationOut == null)
			{
				this.animationOut = GroupAnimationInOutSet.fromPool();
			}
			else
			{
				this.animationOut.clear();
			}
			this.animationOut.fromJson(value);
			if (this._animationOutParams != null) this.animationOut.loadJsonParams(this._animationOutParams);
		}
		return this._animationOutData = value;
	}
	
	private var _animationOutParams:Dynamic;
	private function get_animationOutParams():Dynamic { return this._animationInParams; }
	private function set_animationOutParams(value:Dynamic):Dynamic
	{
		if (value != null && this.animationOut != null)
		{
			this.animationOut.loadJsonParams(value);
		}
		return this._animationOutParams = value;
	}
	
	private var _format:TextFormat = new TextFormat();
	private inline function get_format():TextFormat { return this._format; }
	private function set_format(value:TextFormat):TextFormat
	{
		if (value != null)
		{
			this._format.copyFrom(value);
			if (this._formatData != null) this._format.loadJson(this._formatData);
		}
		return value;
	}
	
	private var _formatData:Dynamic;
	private inline function get_formatData():Dynamic { return this._formatData; }
	private function set_formatData(value:Dynamic):Dynamic
	{
		if (value != null) this._format.loadJson(value);
		return this._formatData = value;
	}
	
	abstract private function get_numChars():Int;
	
	public function new() 
	{
		
	}
	
	public function clear():Void
	{
		this._format.clear();
		
		if (this.animation != null)
		{
			this.animation.pool();
			this.animation = null;
		}
		
		if (this.animationIn != null)
		{
			this.animationIn.pool();
			this.animationIn = null;
		}
		
		if (this.animationOut != null)
		{
			this.animationOut.pool();
			this.animationOut = null;
		}
		
		this.useDefaultAnimation = this.useDefaultAnimationIn = this.useDefaultAnimationOut = this.useDefaultFormat = false;
		
		this._formatData = this._animationData = this.animationInData = this._animationInParams = this._animationOutData = this._animationOutParams = null;
	}
	
	public function setDefaults(format:TextFormat, defaultFormat:TextFormat, animationIn:GroupAnimationInOutSet = null, defaultAnimationIn:GroupAnimationInOutSet = null,
								animationOut:GroupAnimationInOutSet = null, defaultAnimationOut:GroupAnimationInOutSet = null, animation:GroupAnimationRepeatSet = null, defaultAnimation:GroupAnimationRepeatSet = null):Void
	{
		if (!this.useDefaultFormat && format != null)
		{
			this._format.copyFrom(format);
			if (this._formatData != null) this._format.loadJson(this._formatData);
		}
		else if (defaultFormat != null)
		{
			this._format.copyFrom(defaultFormat);
			if (this._formatData != null) this._format.loadJson(this._formatData);
		}
		
		if (this.animationIn == null)
		{
			if (!this.useDefaultAnimationIn && animationIn != null)
			{
				this.animationIn = animationIn.clone();
				if (this._animationInParams != null) this.animationIn.loadJsonParams(this._animationInParams);
			}
			else if (defaultAnimationIn != null)
			{
				this.animationIn = defaultAnimationIn.clone();
				if (this._animationInParams != null) this.animationIn.loadJsonParams(this._animationInParams);
			}
		}
		
		if (this.animationOut == null)
		{
			if (!this.useDefaultAnimationOut && animationOut != null)
			{
				this.animationOut = animationOut.clone();
				if (this._animationOutParams != null) this.animationOut.loadJsonParams(this._animationOutParams);
			}
			else if (defaultAnimationOut != null)
			{
				this.animationOut = defaultAnimationOut.clone();
				if (this._animationOutParams != null) this.animationOut.loadJsonParams(this._animationOutParams);
			}
		}
		
		if (this.animation == null)
		{
			if (!this.useDefaultAnimation && animation != null)
			{
				this.animation = animation.clone();
				if (this._animationParams != null) this.animation.loadJsonParams(this._animationParams);
			}
			else if (defaultAnimation != null)
			{
				this.animation = defaultAnimation.clone();
				if (this._animationParams != null) this.animation.loadJsonParams(this._animationParams);
			}
		}
	}
	
	private function setResultAnimations(result:TextPartLayoutResult):TextPartLayoutResult
	{
		if (this.animation != null) this.animation.clone(result.animation);
		if (this.animationIn != null) this.animationIn.clone(result.animationIn);
		if (this.animationOut != null) this.animationOut.clone(result.animationOut);
		
		return result;
	}
	
	abstract public function pool():Void;
	
	abstract public function getLinePart(style:FontStyle, fontScale:Float):LinePart;
	
	abstract public function getResult(style:FontStyle):TextPartLayoutResult;
	
}