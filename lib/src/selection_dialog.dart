import 'package:material_ui/material_ui.dart';

import 'country_code.dart';
import 'country_localizations.dart';

/// selection dialog used for selection of the country code
class SelectionDialog extends StatefulWidget {
  final List<CountryCode> elements;
  final bool? showCountryOnly;
  final InputDecoration searchDecoration;
  final TextStyle? searchStyle;
  final TextStyle? textStyle;
  final BoxDecoration? boxDecoration;
  final WidgetBuilder? emptySearchBuilder;
  final bool? showFlag;
  final double flagWidth;
  final Decoration? flagDecoration;
  final Size? size;
  final bool hideSearch;
  final bool hideCloseIcon;
  final Icon? closeIcon;
  final BoxDecoration? closeButtonDecoration;

  /// Background color of SelectionDialog
  final Color? backgroundColor;

  /// Boxshaow color of SelectionDialog that matches CountryCodePicker barrier color
  final Color? barrierColor;

  /// elements passed as favorite
  final List<CountryCode> favoriteElements;

  final EdgeInsetsGeometry dialogItemPadding;

  final EdgeInsetsGeometry searchPadding;

  SelectionDialog(
    this.elements,
    this.favoriteElements, {
    Key? key,
    this.showCountryOnly,
    this.emptySearchBuilder,
    InputDecoration searchDecoration = const InputDecoration(),
    this.searchStyle,
    this.textStyle,
    this.boxDecoration,
    this.showFlag,
    this.flagDecoration,
    this.flagWidth = 32,
    this.size,
    this.backgroundColor,
    this.barrierColor,
    this.hideSearch = false,
    this.hideCloseIcon = false,
    this.closeIcon,
    this.closeButtonDecoration,
    this.dialogItemPadding = const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 8,
    ),
    this.searchPadding = const EdgeInsets.symmetric(horizontal: 24),
  }) : searchDecoration = searchDecoration.prefixIcon == null
           ? searchDecoration.copyWith(prefixIcon: const Icon(Icons.search))
           : searchDecoration,
       super(key: key);

  @override
  State<StatefulWidget> createState() => _SelectionDialogState();
}

class _SelectionDialogState extends State<SelectionDialog> {
  /// this is useful for filtering purpose
  late List<CountryCode> filteredElements;
  bool hasSearchText = false;

  int get visibleFavoriteCount =>
      hasSearchText ? 0 : widget.favoriteElements.length;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      clipBehavior: Clip.hardEdge,
      width: widget.size?.width ?? MediaQuery.of(context).size.width * 0.7,
      height: widget.size?.height ?? MediaQuery.of(context).size.height * 0.6,
      decoration:
          widget.boxDecoration ??
          BoxDecoration(
            color:
                widget.backgroundColor ??
                Theme.of(context).dialogTheme.backgroundColor ??
                Theme.of(context).colorScheme.surface,
            // border: Border.all(color: Colors.white24),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: widget.hideCloseIcon ? 16 : 56),
              if (!widget.hideSearch)
                Column(
                  children: [
                    Padding(
                      padding: widget.searchPadding,
                      child: TextField(
                        style: widget.searchStyle,
                        decoration: widget.searchDecoration,
                        onChanged: _filterElements,
                        cursorColor: const Color(0xFFCCDADA),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              Expanded(
                child: ListView.builder(
                  itemCount:
                      visibleFavoriteCount +
                      (visibleFavoriteCount == 0 ? 0 : 1) +
                      (filteredElements.isEmpty ? 1 : filteredElements.length),
                  itemBuilder: (context, index) {
                    if (index < visibleFavoriteCount) {
                      return _CountryOption(
                        country: widget.favoriteElements[index],
                        dialog: widget,
                        onTap: _selectItem,
                      );
                    }
                    if (visibleFavoriteCount > 0) {
                      if (index == visibleFavoriteCount) {
                        return const Divider();
                      }
                      index -= visibleFavoriteCount + 1;
                    }
                    if (filteredElements.isEmpty) {
                      return widget.emptySearchBuilder?.call(context) ??
                          Center(
                            child: Text(
                              CountryLocalizations.of(context)
                                      ?.translate('no_country') ??
                                  'No country found',
                            ),
                          );
                    }
                    return _CountryOption(
                      country: filteredElements[index],
                      dialog: widget,
                      onTap: _selectItem,
                    );
                  },
                ),
              ),
            ],
          ),
          if (!widget.hideCloseIcon)
            Positioned(
              top: 16,
              left: 16,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: widget.closeButtonDecoration,
                  child: widget.closeIcon ?? const Icon(Icons.close, size: 20),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  void initState() {
    filteredElements = widget.elements;
    super.initState();
  }

  void _filterElements(String s) {
    setState(() {
      hasSearchText = s.isNotEmpty;
      s = s.toUpperCase();
      filteredElements = widget.elements
          .where(
            (e) =>
                e.code!.contains(s) ||
                e.dialCode!.contains(s) ||
                e.name!.toUpperCase().contains(s),
          )
          .toList();
    });
  }

  void _selectItem(CountryCode e) {
    Navigator.pop(context, e);
  }
}

class _CountryOption extends StatelessWidget {
  final CountryCode country;
  final SelectionDialog dialog;
  final ValueChanged<CountryCode> onTap;

  const _CountryOption({
    required this.country,
    required this.dialog,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onTap(country),
    child: Padding(padding: dialog.dialogItemPadding, child: _buildOption()),
  );

  Widget _buildOption() {
    return SizedBox(
      width: 400,
      child: Flex(
        direction: Axis.horizontal,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Container(
              alignment: Alignment.centerRight,
              child: Text(
                dialog.showCountryOnly == true
                    ? country.toCountryStringOnly()
                    : country.toLongString(),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                overflow: TextOverflow.fade,
                style: dialog.textStyle,
                maxLines: 1,
              ),
            ),
          ),
          if (dialog.showFlag == true)
            Flexible(
              child: Container(
                margin: const EdgeInsets.only(right: 16.0),
                decoration: dialog.flagDecoration,
                clipBehavior: dialog.flagDecoration == null
                    ? Clip.none
                    : Clip.hardEdge,
                child: Image.asset(
                  country.flagUri!,
                  package: 'country_code_picker',
                  width: dialog.flagWidth,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
