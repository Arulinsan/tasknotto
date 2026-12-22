import 'package:material_ui/material_ui.dart';

import '../theme/flowtask_colors.dart';
import '../widgets/onboarding_components.dart';

class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({
    required this.nameController,
    required this.avatar,
    required this.nameError,
    required this.onNameChanged,
    required this.onAvatarChanged,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final TextEditingController nameController;
  final String avatar;
  final String? nameError;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onAvatarChanged;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final trimmedName = nameController.text.trim();
    return OnboardingStepLayout(
      step: 1,
      title: 'First, what should we call you?',
      subtitle: "Let's personalize your Tasknotto experience.",
      onBack: onBack,
      onContinue: onContinue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: lime,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _AvatarIcon(avatar: avatar, initial: _initial(trimmedName)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Live preview',
                        style: TextStyle(
                          color: onLime,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        trimmedName.isEmpty
                            ? 'Hello, friend!'
                            : 'Hello, $trimmedName!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: onLime),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            key: const ValueKey('onboarding-name'),
            controller: nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Your name',
              hintText: 'Enter your name...',
              errorText: nameError,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: card,
              counterText: '',
            ),
            onChanged: onNameChanged,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Choose an avatar (optional)',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              TextButton(
                onPressed: () => onAvatarChanged('initial'),
                child: const Text('Use initial'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final option in const [
                ('initial', Icons.person, card),
                ('lavender', Icons.wb_sunny, lavender),
                ('butter', Icons.spa, butter),
                ('lime', Icons.bolt, lime),
                ('photo', Icons.add_a_photo_outlined, Color(0xFFF1F1EE)),
              ])
                _AvatarChoice(
                  key: ValueKey('avatar-${option.$1}'),
                  avatar: option.$1,
                  icon: option.$2,
                  color: option.$3,
                  selected: avatar == option.$1,
                  initial: _initial(trimmedName),
                  onTap: () => onAvatarChanged(option.$1),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _initial(String value) => value.isEmpty ? 'F' : value[0].toUpperCase();
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.avatar,
    required this.icon,
    required this.color,
    required this.selected,
    required this.initial,
    required this.onTap,
    super.key,
  });

  final String avatar;
  final IconData icon;
  final Color color;
  final bool selected;
  final String initial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? ink : line,
          width: selected ? 2 : 1,
        ),
      ),
      child: Center(
        child: avatar == 'initial'
            ? Text(initial, style: const TextStyle(fontWeight: FontWeight.w600))
            : Icon(icon, size: 20, color: ink),
      ),
    ),
  );
}

class _AvatarIcon extends StatelessWidget {
  const _AvatarIcon({required this.avatar, required this.initial});

  final String avatar;
  final String initial;

  @override
  Widget build(BuildContext context) {
    const icons = {
      'lavender': (Icons.wb_sunny, lavender, onLavender),
      'butter': (Icons.spa, butter, onButter),
      'lime': (Icons.bolt, ink, Colors.white),
      'photo': (Icons.person, card, muted),
      'initial': (Icons.person, card, ink),
    };
    final choice = icons[avatar] ?? icons['initial']!;
    return CircleAvatar(
      radius: 24,
      backgroundColor: choice.$2,
      foregroundColor: choice.$3,
      child: avatar == 'initial'
          ? Text(initial, style: const TextStyle(fontWeight: FontWeight.w600))
          : Icon(choice.$1, size: 22),
    );
  }
}
