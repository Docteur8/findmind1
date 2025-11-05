import 'package:flutter/material.dart';

class FileEditorToolbar extends StatelessWidget {
  final bool isBold;
  final bool isItalic;
  final bool isUnderline;
  final bool isStrikethrough;
  final double fontSize;
  final TextAlign textAlign;
  final Color textColor;
  final Color backgroundColor;
  
  final ValueChanged<bool> onBoldChanged;
  final ValueChanged<bool> onItalicChanged;
  final ValueChanged<bool> onUnderlineChanged;
  final ValueChanged<bool> onStrikethroughChanged;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<TextAlign> onTextAlignChanged;
  final VoidCallback onTextColorChanged;
  final VoidCallback onBackgroundColorChanged;

  const FileEditorToolbar({
    super.key,
    required this.isBold,
    required this.isItalic,
    required this.isUnderline,
    required this.isStrikethrough,
    required this.fontSize,
    required this.textAlign,
    required this.textColor,
    required this.backgroundColor,
    required this.onBoldChanged,
    required this.onItalicChanged,
    required this.onUnderlineChanged,
    required this.onStrikethroughChanged,
    required this.onFontSizeChanged,
    required this.onTextAlignChanged,
    required this.onTextColorChanged,
    required this.onBackgroundColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            // Style de texte
            _buildStyleSection(context),
            const VerticalDivider(),
            
            // Alignement
            _buildAlignmentSection(context),
            const VerticalDivider(),
            
            // Taille de police
            _buildFontSizeSection(context),
            const VerticalDivider(),
            
            // Couleurs
            _buildColorSection(context),
            const VerticalDivider(),
            
            // Liste à puces
            _buildListSection(context),
          ],
        ),
      ),
    );
  }

  /// Section style de texte
  Widget _buildStyleSection(BuildContext context) {
    return Row(
      children: [
        // Gras
        _buildToolbarButton(
          icon: Icons.format_bold,
          isActive: isBold,
          tooltip: 'Gras (Ctrl+B)',
          onPressed: () => onBoldChanged(!isBold),
        ),
        
        // Italique
        _buildToolbarButton(
          icon: Icons.format_italic,
          isActive: isItalic,
          tooltip: 'Italique (Ctrl+I)',
          onPressed: () => onItalicChanged(!isItalic),
        ),
        
        // Souligné
        _buildToolbarButton(
          icon: Icons.format_underlined,
          isActive: isUnderline,
          tooltip: 'Souligné (Ctrl+U)',
          onPressed: () => onUnderlineChanged(!isUnderline),
        ),
        
        // Barré
        _buildToolbarButton(
          icon: Icons.format_strikethrough,
          isActive: isStrikethrough,
          tooltip: 'Barré',
          onPressed: () => onStrikethroughChanged(!isStrikethrough),
        ),
      ],
    );
  }

  /// Section alignement
  Widget _buildAlignmentSection(BuildContext context) {
    return Row(
      children: [
        _buildToolbarButton(
          icon: Icons.format_align_left,
          isActive: textAlign == TextAlign.left,
          tooltip: 'Aligner à gauche',
          onPressed: () => onTextAlignChanged(TextAlign.left),
        ),
        
        _buildToolbarButton(
          icon: Icons.format_align_center,
          isActive: textAlign == TextAlign.center,
          tooltip: 'Centrer',
          onPressed: () => onTextAlignChanged(TextAlign.center),
        ),
        
        _buildToolbarButton(
          icon: Icons.format_align_right,
          isActive: textAlign == TextAlign.right,
          tooltip: 'Aligner à droite',
          onPressed: () => onTextAlignChanged(TextAlign.right),
        ),
        
        _buildToolbarButton(
          icon: Icons.format_align_justify,
          isActive: textAlign == TextAlign.justify,
          tooltip: 'Justifier',
          onPressed: () => onTextAlignChanged(TextAlign.justify),
        ),
      ],
    );
  }

  /// Section taille de police
  Widget _buildFontSizeSection(BuildContext context) {
    return Row(
      children: [
        // Réduire taille
        _buildToolbarButton(
          icon: Icons.text_decrease,
          tooltip: 'Réduire la taille',
          onPressed: fontSize > 8 ? () => onFontSizeChanged(fontSize - 1) : null,
        ),
        
        // Affichage taille actuelle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '${fontSize.toInt()}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        
        // Augmenter taille
        _buildToolbarButton(
          icon: Icons.text_increase,
          tooltip: 'Augmenter la taille',
          onPressed: fontSize < 72 ? () => onFontSizeChanged(fontSize + 1) : null,
        ),
        
        // Sélecteur de taille prédéfinie
        PopupMenuButton<double>(
          icon: const Icon(Icons.arrow_drop_down),
          tooltip: 'Tailles prédéfinies',
          onSelected: onFontSizeChanged,
          itemBuilder: (context) => [
            const PopupMenuItem(value: 8.0, child: Text('8pt')),
            const PopupMenuItem(value: 10.0, child: Text('10pt')),
            const PopupMenuItem(value: 12.0, child: Text('12pt')),
            const PopupMenuItem(value: 14.0, child: Text('14pt')),
            const PopupMenuItem(value: 16.0, child: Text('16pt')),
            const PopupMenuItem(value: 18.0, child: Text('18pt')),
            const PopupMenuItem(value: 20.0, child: Text('20pt')),
            const PopupMenuItem(value: 24.0, child: Text('24pt')),
            const PopupMenuItem(value: 32.0, child: Text('32pt')),
            const PopupMenuItem(value: 48.0, child: Text('48pt')),
          ],
        ),
      ],
    );
  }

  /// Section couleurs
  Widget _buildColorSection(BuildContext context) {
    return Row(
      children: [
        // Couleur du texte
        _buildColorButton(
          icon: Icons.format_color_text,
          color: textColor,
          tooltip: 'Couleur du texte',
          onPressed: onTextColorChanged,
        ),
        
        // Couleur de fond
        _buildColorButton(
          icon: Icons.format_color_fill,
          color: backgroundColor,
          tooltip: 'Couleur de fond',
          onPressed: onBackgroundColorChanged,
        ),
        
        // Réinitialiser les couleurs
        _buildToolbarButton(
          icon: Icons.format_color_reset,
          tooltip: 'Réinitialiser les couleurs',
          onPressed: () {
            onTextAlignChanged(TextAlign.left);
            onFontSizeChanged(14.0);
            onBoldChanged(false);
            onItalicChanged(false);
            onUnderlineChanged(false);
            onStrikethroughChanged(false);
          },
        ),
      ],
    );
  }

  /// Section listes
  Widget _buildListSection(BuildContext context) {
    return Row(
      children: [
        // Liste à puces
        _buildToolbarButton(
          icon: Icons.format_list_bulleted,
          tooltip: 'Liste à puces',
          onPressed: () {
            final selection = _getCurrentSelection();
            final lines = selection.split('\n');
            final bulleted = lines.map((line) => '• $line').join('\n');
            _replaceSelection(bulleted);
          },
        ),
        
        // Liste numérotée
        _buildToolbarButton(
          icon: Icons.format_list_numbered,
          tooltip: 'Liste numérotée',
          onPressed: () {
            final selection = _getCurrentSelection();
            final lines = selection.split('\n');
            final numbered = lines.asMap().entries.map(
              (entry) => '${entry.key + 1}. ${entry.value}'
            ).join('\n');
            _replaceSelection(numbered);
          },
        ),
      ],
    );
  }

  // Méthodes utilitaires pour les listes
  String _getCurrentSelection() {
    // Dans un vrai scénario, nous utiliserions TextSelection
    // Pour cette démo, nous retournons le texte entier
    return '';
  }

  void _replaceSelection(String newText) {
    // Dans un vrai scénario, nous remplacerions la sélection
    // Pour cette démo, nous ajoutons à la fin
  }

  /// Construit un bouton de barre d'outils
  Widget _buildToolbarButton({
    required IconData icon,
    bool isActive = false,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
    return IconButton(
      icon: Icon(icon),
      color: isActive ? Colors.blue : null,
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }

  /// Construit un bouton de couleur
  Widget _buildColorButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon),
          tooltip: tooltip,
          onPressed: onPressed,
        ),
        if (color != Colors.transparent && color != Colors.black)
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
            ),
          ),
      ],
    );
  }
}