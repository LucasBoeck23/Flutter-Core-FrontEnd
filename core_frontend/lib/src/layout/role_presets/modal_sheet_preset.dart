library;

import 'package:flutter/material.dart';

import '../../components/ui_role.dart';
import '../../responsive/core_breakpoint.dart';
import '../core_layout_context.dart';
import '../core_layout_preset.dart';
import '../layout_helpers.dart';

final class ModalSheetLayoutPreset extends CoreLayoutPreset {
  const ModalSheetLayoutPreset() : super(name: 'modal_sheet');

  @override
  Widget render(BuildContext context, CoreLayoutContext ctx) {
    final double pad = ctx.breakpoint.padding(ctx.tokens.spacing);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<Widget>? header = ctx.roles[UiRole.header];
    final List<Widget> contentWidgets = <Widget>[
      ...?ctx.roles[UiRole.hero],
      ...?ctx.roles[UiRole.body],
      ...?ctx.roles[UiRole.carousel],
      ...?ctx.roles[UiRole.grid],
      ...?ctx.roles[UiRole.list],
      ...?ctx.roles[UiRole.card],
    ];
    final List<Widget>? actions = ctx.roles[UiRole.actions];
    final List<Widget>? footer = ctx.roles[UiRole.footer];

    return Material(
      color: scheme.surface,
      elevation: ctx.tokens.elevation.elevationOverlay,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(ctx.tokens.radius.radiusL),
          topEnd: Radius.circular(ctx.tokens.radius.radiusL),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (header != null && header.isNotEmpty) ...<Widget>[
              SizedBox(height: pad),
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: pad),
                child: stackVertical(header, pad),
              ),
              SizedBox(height: pad),
            ],
            if (contentWidgets.isNotEmpty)
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: joinWithGap(contentWidgets, pad),
                  ),
                ),
              ),
            if (footer != null && footer.isNotEmpty) ...<Widget>[
              SizedBox(height: pad),
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: pad),
                child: stackVertical(footer, pad),
              ),
            ],
            if (actions != null && actions.isNotEmpty) ...<Widget>[
              SizedBox(height: pad),
              Padding(
                padding: EdgeInsetsDirectional.all(pad),
                child: stackVertical(actions, pad),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
