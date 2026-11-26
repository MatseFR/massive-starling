package massive.text.lang;
import massive.text.MassiveFont;
import massive.text.internal.ElementLocation;

/**
 * ...
 * @author Matse
 */
abstract class LangRules 
{
	public var pauseMap:Map<Int, Float> = new Map<Int, Float>();
	
	public function new() 
	{
		
	}
	
	public function dispose():Void
	{
		this.pauseMap.clear();
		this.pauseMap = null;
	}
	
	public function addPauseForChar(char:String, pauseDuration:Float):Void
	{
		this.pauseMap.set(char.charCodeAt(0), pauseDuration);
	}
	
	public function addPauseForCharID(charID:Int, pauseDuration:Float):Void
	{
		this.pauseMap.set(charID, pauseDuration);
	}
	
	abstract public function applyToFont(font:MassiveFont):Void;
	
	abstract public function applyToFontStyle(style:FontStyle):Void;
	
	abstract public function getBreakIndexWithHyphens(chars:Array<ElementLocation>, fromIndex:Int, minWordLength:Int):Int;
	
	abstract public function getBreakIndex(chars:Array<ElementLocation>, fromIndex:Int):Int;
	
}