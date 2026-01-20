import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_theme.dart';

// থিম সেটিংস উইজেট - অ্যাপের থিম কনফিগারেশনের জন্য
class ThemeSettings extends StatelessWidget {
  const ThemeSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context); // থিম প্রোভাইডার ইনস্ট্যান্স
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'থিম সেটিংস',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildThemeSelector(context, themeProvider), // থিম নির্বাচক
          const SizedBox(height: 24),
          // কাস্টম থিম নির্বাচিত হলে কালার কাস্টমাইজার দেখান
          if (themeProvider.themeType == ThemeType.custom)
            _buildColorCustomizer(context, themeProvider), // কালার কাস্টমাইজার
        ],
      ),
    );
  }

  // থিম নির্বাচনের জন্য উইজেট
  Widget _buildThemeSelector(BuildContext context, ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'থিম মোড',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // লাইট থিম অপশন
            _themeOption(
              context,
              'লাইট',
              ThemeType.light,
              themeProvider,
              Icons.light_mode,
            ),
            // ডার্ক থিম অপশন
            _themeOption(
              context,
              'ডার্ক',
              ThemeType.dark,
              themeProvider,
              Icons.dark_mode,
            ),
            // কাস্টম থিম অপশন
            _themeOption(
              context,
              'কাস্টম',
              ThemeType.custom,
              themeProvider,
              Icons.color_lens,
            ),
          ],
        ),
      ],
    );
  }

  // একটি থিম অপশনের জন্য উইজেট
  Widget _themeOption(
    BuildContext context,
    String label,
    ThemeType type,
    ThemeProvider provider,
    IconData icon,
  ) {
    final isSelected = provider.themeType == type; // বর্তমানে নির্বাচিত কিনা
    
    return InkWell(
      onTap: () => provider.setThemeType(type), // থিম পরিবর্তন করুন
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          // নির্বাচিত হলে প্রাইমারি রঙ, নইলে স্বচ্ছ
          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8), // গোলাকার কোণা
          border: Border.all(
            color: isSelected 
                ? Theme.of(context).colorScheme.primary 
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              // নির্বাচিত হলে সাদা, নইলে থিম রঙ
              color: isSelected 
                  ? Theme.of(context).colorScheme.onPrimary 
                  : Theme.of(context).iconTheme.color,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                // নির্বাচিত হলে সাদা, নইলে থিম রঙ
                color: isSelected 
                    ? Theme.of(context).colorScheme.onPrimary 
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // কাস্টম কালার নির্বাচনের জন্য উইজেট
  Widget _buildColorCustomizer(BuildContext context, ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'কাস্টম কালার',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        // প্রাইমারি কালার পিকার
        _colorPicker(
          context,
          'প্রাইমারি কালার',
          themeProvider.primaryColor,
          (color) => themeProvider.setCustomColors(primaryColor: color),
        ),
        const SizedBox(height: 16),
        // সেকেন্ডারি কালার পিকার
        _colorPicker(
          context,
          'সেকেন্ডারি কালার',
          themeProvider.accentColor,
          (color) => themeProvider.setCustomColors(accentColor: color),
        ),
      ],
    );
  }

  // কালার পিকার উইজেট
  Widget _colorPicker(
    BuildContext context,
    String label,
    Color currentColor,
    Function(Color) onColorChanged,
  ) {
    // উপলব্ধ রঙের তালিকা
    final List<Color> colorOptions = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        // রঙের অপশনগুলি গ্রিড আকারে দেখান
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colorOptions.map((color) {
            final isSelected = currentColor.toARGB32() == color.toARGB32(); // বর্তমানে নির্বাচিত কিনা
            
            return GestureDetector(
              onTap: () => onColorChanged(color), // নতুন রঙ নির্বাচন করুন
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle, // গোলাকার আকৃতি
                  border: Border.all(
                    // নির্বাচিত হলে সাদা বর্ডার
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: 2,
                  ),
                  // নির্বাচিত হলে ছায়া প্রভাব
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withAlpha((255 * 0.6).round()),
                            blurRadius: 8,
                            spreadRadius: 2,
                          )
                        ]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}