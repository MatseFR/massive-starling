package;

import starling.display.Sprite;
import starling.text.BitmapFont;
import starling.text.TextField;
import starling.text.TextFieldAutoSize;
import starling.utils.Align;

/**
 * ...
 * @author Matse
 */
class StarlingTextFieldTest extends Sprite 
{
	private var _tf:TextField;
	
	public function new() 
	{
		super();
		
		this._tf = new TextField(200, 20, "lorem ipsum etc");
		this._tf.format.font = BitmapFont.MINI;
		this._tf.format.size = BitmapFont.NATIVE_SIZE * 2;
		this._tf.format.color = 0xffffff;
		
		this._tf.format.verticalAlign = Align.CENTER;
		this._tf.autoSize = TextFieldAutoSize.BOTH_DIRECTIONS;
		
		this._tf.x = 100;
		this._tf.y = 100;
		addChild(this._tf);
	}
	
}