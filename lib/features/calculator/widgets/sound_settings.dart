import 'package:flutter/material.dart';
import '../../../utils/helpers/sound_manager.dart';

// সাউন্ড সেটিংস উইজেট - ক্যালকুলেটরের সাউন্ড কনফিগারেশনের জন্য
class SoundSettings extends StatefulWidget {
  const SoundSettings({super.key});

  @override
  State<SoundSettings> createState() => _SoundSettingsState();
}

class _SoundSettingsState extends State<SoundSettings> {
  final SoundManager _soundManager = SoundManager(); // সাউন্ড ম্যানেজার ইনস্ট্যান্স
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'সাউন্ড সেটিংস',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildSoundToggle(), // সাউন্ড চালু/বন্ধ টগল
          const SizedBox(height: 16),
          // সাউন্ড চালু থাকলে অতিরিক্ত অপশন দেখান
          if (_soundManager.isSoundEnabled) ...[  
            _buildVolumeSlider(), // ভলিউম স্লাইডার
            const SizedBox(height: 24),
            _buildSoundSelector(), // সাউন্ড টাইপ নির্বাচক
          ],
        ],
      ),
    );
  }

  // সাউন্ড চালু/বন্ধ করার টগল সুইচ
  Widget _buildSoundToggle() {
    return SwitchListTile(
      title: const Text('সাউন্ড এনাবল করুন'),
      value: _soundManager.isSoundEnabled,
      onChanged: (value) {
        setState(() {
          _soundManager.setSoundEnabled(value);
        });
      },
    );
  }

  // ভলিউম নিয়ন্ত্রণ স্লাইডার
  Widget _buildVolumeSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ভলিউম'),
        Slider(
          value: _soundManager.volume,
          min: 0.0,
          max: 1.0,
          divisions: 10, // ১০টি ধাপে ভাগ
          label: '${(_soundManager.volume * 100).round()}%', // শতকরা হিসেবে দেখান
          onChanged: (value) {
            setState(() {
              _soundManager.setVolume(value);
            });
          },
        ),
      ],
    );
  }

  // সাউন্ড টাইপ নির্বাচনের জন্য উইজেট
  Widget _buildSoundSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('সাউন্ড টাইপ'),
        const SizedBox(height: 8),
        // উপলব্ধ সাউন্ডগুলির তালিকা
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: SoundManager.availableSounds.map((sound) {
            final isSelected = _soundManager.currentSound == sound; // বর্তমানে নির্বাচিত কিনা
            final soundName = sound.split('.').first; // ফাইল এক্সটেনশন ছাড়া নাম
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  _soundManager.setCurrentSound(sound); // নতুন সাউন্ড সেট করুন
                  _soundManager.playButtonSound(); // নমুনা সাউন্ড বাজান
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  // নির্বাচিত হলে প্রাইমারি রঙ, নইলে স্বচ্ছ
                  color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20), // গোলাকার কোণা
                  border: Border.all(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary 
                        : Theme.of(context).dividerColor,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.music_note,
                      size: 16,
                      // নির্বাচিত হলে সাদা, নইলে থিম রঙ
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimary 
                          : Theme.of(context).iconTheme.color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      soundName,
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
          }).toList(),
        ),
        const SizedBox(height: 16),
        // সাউন্ড টেস্ট করার বাটন
        ElevatedButton.icon(
          onPressed: () {
            _soundManager.playButtonSound(); // বর্তমান সাউন্ড বাজান
          },
          icon: const Icon(Icons.play_arrow),
          label: const Text('সাউন্ড টেস্ট করুন'),
        ),
      ],
    );
  }
}