package massive.animation.group.repeat;

import massive.animation.group.AnimObject;
import massive.display.Img;
import massive.animation.group.GroupAnimationRepeat;
import massive.util.MassiveTint;
import openfl.Vector;

/**
 * ...
 * @author Matse
 */
class ColorOffsetCycle extends GroupAnimationRepeat 
{
	private static var _POOL:Array<ColorOffsetCycle> = new Array<ColorOffsetCycle>();
	
	public static function fromPool(id:String):ColorOffsetCycle
	{
		return _POOL.length != 0 ? _POOL.pop().setFromPool(id) : new ColorOffsetCycle(id);
	}
	
	public var charDelay:Float = 0.0;
	public var charsByStep:Int = 1;
	public var colors(default, null):Array<MassiveTint> = new Array<MassiveTint>();
	public var numColors(get, never):Int;
	
	private function get_numColors():Int { return this.colors.length; }
	
	private var _numSteps:Int;
	
	public function new(id:String) 
	{
		super(id);
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.0;
		this.charsByStep = 1;
		for (i in 0...this.colors.length)
		{
			this.colors[i].pool();
		}
		this.colors.resize(0);
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function addColor(color:MassiveTint):Void
	{
		this.colors[this.colors.length] = color;
	}
	
	#if flash
	override public function init(imgs:Vector<Img>):Void
	#else
	override public function init(imgs:Array<Img>):Void
	#end
	{
		super.init(imgs);
		
		this._numSteps = this.colors.length;
		
		var step:Int = 0;
		var charCount:Int = 0;
		var color:MassiveTint;
		var nextColor:MassiveTint;
		
		var delay:Float = -this.delay;
		var img:Img;
		var obj:AnimObject;
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			obj = this._animObjects[i];
			
			color = this.colors[step];
			nextColor = this.colors[(step + 1) % this._numSteps];
			
			img.redOffset = color.redValue;
			img.greenOffset = color.greenValue;
			img.blueOffset = color.blueValue;
			img.alphaOffset = color.alpha;
			
			obj.step = step;
			obj.time = delay;
			obj.value1 = nextColor.redValue;
			obj.value2 = nextColor.greenValue;
			obj.value3 = nextColor.blueValue;
			
			//delay -= this.charDelay;
			
			++charCount;
			if (charCount >= charsByStep)
			{
				charCount = 0;
				++step;
				if (step == this._numSteps) step = 0;
			}
		}
	}
	
	public function skip():Void
	{
		var step:Int = 0;
		var charCount:Int = 0;
		var color:MassiveTint;
		var img:Img;
		
		for (i in 0...this.numObjects)
		{
			img = this._imgs[i];
			
			color = this.colors[step];
			
			img.redOffset = color.redValue;
			img.greenOffset = color.greenValue;
			img.blueOffset = color.blueValue;
			img.alphaOffset = color.alphaValue;
			
			++charCount;
			if (charCount >= charsByStep)
			{
				charCount = 0;
				++step;
				if (step == this._numSteps) step = 0;
			}
		}
	}
	
	public function advanceTime(time:Float):Void
	{
		var img:Img;
		var obj:AnimObject;
		var color:MassiveTint;
		var nextStep:Int;
		var progress:Float;
		
		for (i in 0...this.numObjects)
		{
			obj = this._animObjects[i];
			obj.time += time;
			
			color = this.colors[obj.step];
			img = this._imgs[i];
			
			progress = this._transition(obj.time / this.duration);
			
			if (progress < 1.0)
			{
				img.redOffset = color.redValue + (obj.value1 - color.redValue) * progress;
				img.greenOffset = color.greenValue + (obj.value2 - color.greenValue) * progress;
				img.blueOffset = color.blueValue + (obj.value3 - color.blueValue) * progress;
			}
			else
			{
				img.redOffset = obj.value1;
				img.greenOffset = obj.value2;
				img.blueOffset = obj.value3;
				
				++obj.step;
				if (obj.step >= this._numSteps) obj.step = 0;
				nextStep = obj.step + 1;
				if (nextStep >= this._numSteps) nextStep = 0;
				
				color = this.colors[nextStep];
				obj.value1 = color.redValue;
				obj.value2 = color.greenValue;
				obj.value3 = color.blueValue;
				
				obj.time -= this.duration;
			}
		}
	}
	
	public function clone():GroupAnimationRepeat
	{
		var anim:ColorOffsetCycle = fromPool(this.id);
		
		super.cloneTo(anim);
		
		anim.charDelay = this.charDelay;
		anim.charsByStep = this.charsByStep;
		
		for (i in 0...this.colors.length)
		{
			anim.colors[i] = this.colors[i].clone();
		}
		
		return anim;
	}
	
	override public function loadJson(json:Dynamic):Void 
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.charsByStep != null) this.charsByStep = json.charsByStep;
		
		var tint:MassiveTint;
		var data:Array<Dynamic> = json.colors;
		if (data != null)
		{
			for (i in 0...data.length)
			{
				tint = MassiveTint.fromPool();
				tint.fromJson(data[i]);
				this.colors[this.colors.length] = tint;
			}
		}
	}
	
	private function setFromPool(id:String):ColorOffsetCycle
	{
		this.id = id;
		return this;
	}
	
}