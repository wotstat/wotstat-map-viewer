package wotstat.mapviewer {
  import flash.text.TextField;
  import flash.text.TextFormat;
  import flash.utils.Dictionary;
  import net.wg.gui.components.controls.DropDownListItemRendererSound;
  import scaleform.clik.controls.ScrollingList;
  import scaleform.clik.utils.ConstrainedElement;

  public class MapList extends ScrollingList {
    public var eventsLabel:String = '';
    private var textRightMargins:Dictionary = new Dictionary(true);

    override protected function initialize():void {
      // CoreList needs authored bounds to rescale its renderer container.
      graphics.beginFill(0, 0);
      graphics.drawRect(0, 0, 1, 1);
      graphics.endFill();
      super.initialize();
    }

    override protected function populateData(items:Array):void {
      super.populateData(items);
      for (var i:int = 0; i < _renderers.length; ++i) {
        var renderer:DropDownListItemRendererSound = _renderers[i] as DropDownListItemRendererSound;
        if (!renderer) continue;
        var bounds:ConstrainedElement = renderer.constraints.getElement('textField');
        if (textRightMargins[renderer] === undefined) textRightMargins[renderer] = bounds.right;
        // Restore the native text width when a renderer is reused after scrolling.
        bounds.right = textRightMargins[renderer];
        renderer.invalidateSize();
        renderer.validateNow();
        var badge:TextField = renderer.getChildByName('wotstatEventsBadge') as TextField;
        if (i >= items.length || !items[i].dynamicEvents) {
          if (badge) badge.visible = false;
          continue;
        }
        if (!badge) {
          badge = App.textMgr.createTextField();
          badge.name = 'wotstatEventsBadge';
          badge.defaultTextFormat = new TextFormat('$FieldFont', 10, 0xB5A77D, null, null, null, null, null, 'right');
          badge.embedFonts = true;
          badge.selectable = badge.mouseEnabled = false;
          renderer.addChild(badge);
        }
        badge.visible = true;
        badge.text = eventsLabel;
        badge.scaleX = badge.scaleY = 1;
        badge.width = badge.textWidth + 5;
        badge.height = 20;
        badge.scaleX = 1 / renderer.scaleX;
        badge.scaleY = 1 / renderer.scaleY;
        badge.x = renderer.textField.x + renderer.textField.width - badge.width - 6;
        badge.y = 3 / renderer.scaleY;
        // Native constraints counter-scale text and reapply its width on hover.
        // Reserve the badge in those same logical coordinates for every state.
        bounds.right += (badge.width + 10) * renderer.scaleX;
        renderer.invalidateSize();
        renderer.validateNow();
      }
    }
  }
}
