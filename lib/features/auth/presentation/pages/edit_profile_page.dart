import 'dart:io';

import '../../../../src.dart';

/// Profilni tahrirlash (dizayn 6.8) va "Profil rasmi" oynasi (6.9).
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _store = sl<ProfileExtrasStore>();
  /// Email, tug'ilgan sana, jins — serverdagi qiymat (bo'lsa), aks holda
  /// qurilmada saqlangani; rasm, saqlash va o'chirish holati.
  late final _edit = () {
    final local = _store.read();
    final user = context.read<AuthBloc>().state.user;
    return EditProfileCubit(
      sl<UpdateProfileUseCase>(),
      sl<SendDeleteAccountCodeUseCase>(),
      _store,
      extras: local.copyWith(
        email: (user?.email ?? '').isNotEmpty ? user!.email : null,
        birthDate: user?.birthDate,
        gender: user?.gender,
      ),
      name: user?.fullName ?? '',
    );
  }();
  ProfileExtras get _extras => _edit.state.extras;
  late final TextEditingController _name = TextEditingController(text: _edit.state.name);
  late final TextEditingController _phone = TextEditingController(text: _phoneText());
  late final TextEditingController _email = TextEditingController(text: _extras.email);
  bool get _saving => _edit.state.saving;
  bool get _deleting => _edit.state.deleting;

  /// Rasm o'chirildi (saqlashda serverdan ham o'chiriladi).
  bool get _removeAvatar => _edit.state.removeAvatar;

  UserEntity? get _user => context.read<AuthBloc>().state.user;

  /// Serverdagi rasm (lokal rasm tanlanmagan / o'chirilmagan bo'lsa).
  String? get _serverAvatar {
    final user = _user;
    if (_removeAvatar || user == null || !user.hasAvatar) return null;
    return user.avatarUrl;
  }

  String _phoneText() {
    final local = PhoneUtils.local9(context.read<AuthBloc>().state.user?.phone ?? '');
    if (local.length != 9) return '';
    return '${local.substring(0, 2)} ${local.substring(2, 5)} '
        '${local.substring(5, 7)} ${local.substring(7)}';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _edit.close();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final s = context.s;
    final choice = await ImageSourceSheet.show(
      context,
      title: s.profilePhoto,
      showDelete: _extras.avatarPath != null || _serverAvatar != null,
    );
    if (choice == null || !mounted) return;
    if (choice == ImageSourceChoice.delete) {
      _edit.removeAvatar();
      return;
    }
    // Server 2 MB gacha qabul qiladi — rasmni kichraytirib olamiz.
    final file = await pickImageFrom(choice, maxSize: 1080, quality: 85);
    if (file == null || !mounted) return;
    _edit.pickAvatar(file.path);
  }

  /// iOS uslubidagi g'ildirakli sana tanlagich (kun · oy · yil).
  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await AppWheelDatePicker.show(
      context,
      title: context.s.birthDate,
      initial: _extras.birthDate ?? DateTime(now.year - 25),
      first: DateTime(1920),
      last: now,
    );
    if (picked != null && mounted) _edit.birthDate(picked);
  }

  Future<void> _deleteAccount() async {
    final s = context.s;
    final ok = await AppConfirmSheet.show(
      context,
      title: s.deleteAccountTitle,
      message: s.deleteAccountConfirm,
      confirmLabel: s.deleteAccount,
    );
    if (!ok || !mounted) return;

    // 1) SMS kod (`POST /user/security/account/send-code`).
    // Xato bo'lsa — xabar (listener).
    if (!await _edit.sendDeleteCode() || !mounted) return;

    // 2) Kod bilan o'chirish (`DELETE /user/security/account {code}`).
    final phone = context.read<AuthBloc>().state.user?.phone ?? '';
    final deleted = await _DeleteAccountCodeSheet.show(context, phone: phone);
    if (deleted != true || !mounted) return;
    await _store.save(const ProfileExtras());
    if (!mounted) return;
    AppToast.success(context, context.s.accountDeleted);
    // Sessiya tozalanadi va ilova splash sahifasiga qaytadi (main.dart).
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    _edit.save(fullName: _name.text.trim(), email: _email.text.trim());
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<EditProfileCubit, EditProfileState>(
        bloc: _edit,
        listenWhen: (a, b) => a.errorSeq != b.errorSeq || (a.saved == null && b.saved != null),
        listener: (context, state) {
          final user = state.saved;
          if (user != null) {
            context.read<AuthBloc>().add(AuthUserChanged(user));
            AppToast.success(context, context.s.profileSaved);
            context.pop();
          } else if (state.error != null) {
            AppToast.error(context, state.error!);
          }
        },
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final birth = _extras.birthDate;
    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.editProfile),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 20 + JobbankAppBar.topInset(context), 20, 16),
          children: [
            Center(
              child: GestureDetector(
                onTap: _changePhoto,
                child: Column(
                  children: [
                    ProfileAvatar(
                      size: 96,
                      initials: _initials(_name.text),
                      imagePath: _extras.avatarPath,
                      imageUrl: _serverAvatar,
                      badge: true,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.changePhoto,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _name,
              label: s.fullName,
              hint: s.yourNameHint,
              requiredMark: true,
              textInputAction: TextInputAction.next,
              prefix: AppSvgIcon(context.appSvgs.profile, size: 20, color: c.textSecondary),
              onChanged: _edit.nameChanged,
              validator: (v) => (v == null || v.trim().isEmpty) ? s.requiredField : null,
            ),
            const SizedBox(height: 14),
            FieldLabel(label: s.phoneNumberLabel),
            const SizedBox(height: 8),
            _PhoneRow(phone: _phone.text),
            const SizedBox(height: 8),
            Text(
              s.phoneChangeHint,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.textSecondary),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _email,
              label: s.emailOptional,
              hint: s.emailHint,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              prefix: AppSvgIcon(context.appSvgs.envelope, size: 20, color: c.textSecondary),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                    ? null
                    : s.invalidEmail;
              },
            ),
            const SizedBox(height: 14),
            FieldLabel(label: s.birthDateOptional),
            const SizedBox(height: 8),
            _PickerBox(
              icon: context.appSvgs.calendar,
              text: birth == null
                  ? s.unknownValue
                  : '${birth.day.toString().padLeft(2, '0')}.'
                      '${birth.month.toString().padLeft(2, '0')}.${birth.year}',
              muted: birth == null,
              onTap: _pickBirthDate,
            ),
            const SizedBox(height: 14),
            FieldLabel(label: s.gender),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, value, label) in [(0, 'male', s.male), (1, 'female', s.female)]) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _GenderOption(
                      label: label,
                      selected: _extras.gender == value,
                      onTap: () => _edit.gender(value),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: GestureDetector(
                  onTap: _deleting || _saving ? null : _deleteAccount,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_deleting)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: c.danger),
                        )
                      else
                        AppSvgIcon(context.appSvgs.delete, size: 16, color: c.danger),
                      const SizedBox(width: 6),
                      Text(
                        s.deleteAccount,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.danger),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(label: s.save, loading: _saving, onPressed: _deleting ? null : _save),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

/// Gradient doira: bosh harflar yoki tanlangan rasm, ixtiyoriy 📷 belgisi.
class ProfileAvatar extends StatelessWidget {
  final double size;
  final String initials;
  final String? imagePath;

  /// Serverdagi rasm (lokal [imagePath] bo'lmasa ko'rsatiladi).
  final String? imageUrl;
  final bool badge;

  const ProfileAvatar({
    super.key,
    required this.size,
    required this.initials,
    this.imagePath,
    this.imageUrl,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final path = imagePath;
    final hasImage = path != null && File(path).existsSync();
    final url = imageUrl;
    final initialsText = Text(
      initials,
      style: TextStyle(
        fontSize: size / 3,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [context.color.gradientStart, context.color.gradientEnd],
              ),
            ),
            child: hasImage
                ? Image.file(
                    File(path),
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    cacheWidth: imageDecodeWidth(context, width: size, height: size),
                  )
                : (url != null && url.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: url,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        memCacheWidth: imageDecodeWidth(context, width: size, height: size),
                        placeholder: (_, _) => initialsText,
                        errorWidget: (_, _, _) => initialsText,
                      )
                    : initialsText,
          ),
          if (badge)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surface, width: 3),
                ),
                child: AppSvgIcon(context.appSvgs.camera, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

/// "+998 | 90 123 45 67 ……… ✓ Tasdiqlangan" (o'zgartirib bo'lmaydi).
class _PhoneRow extends StatelessWidget {
  final String phone;

  const _PhoneRow({required this.phone});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          const Text('🇺🇿', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text('+998', style: TextStyle(fontSize: 16, color: c.textPrimary)),
          const SizedBox(width: 10),
          Container(width: 1, height: 22, color: c.border),
          const SizedBox(width: 10),
          Expanded(
            child: Text(phone, style: TextStyle(fontSize: 16, color: c.textPrimary)),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
            decoration: BoxDecoration(
              color: c.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSvgIcon(context.appSvgs.shieldDoneBold, size: 12, color: c.success),
                const SizedBox(width: 4),
                Text(
                  s.phoneVerified,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.success),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerBox extends StatelessWidget {
  final String icon;
  final String text;
  final VoidCallback onTap;

  /// Qiymat tanlanmagan ("Noma'lum") — kulrang matn.
  final bool muted;

  const _PickerBox({
    required this.icon,
    required this.text,
    required this.onTap,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                AppSvgIcon(icon, size: 20, color: c.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(fontSize: 16, color: muted ? c.hint : c.textPrimary),
                  ),
                ),
                AppSvgIcon(context.appSvgs.chevronDown, size: 18, color: c.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenderOption({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 46,
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.10) : c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.primary : c.border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.primary : c.border,
                  width: selected ? 5 : 1.5,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.primary : c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Hisobni o'chirishni SMS kod bilan tasdiqlash oynasi. `true` — o'chirildi.
class _DeleteAccountCodeSheet extends StatefulWidget {
  final String phone;

  const _DeleteAccountCodeSheet({required this.phone});

  static Future<bool?> show(BuildContext context, {required String phone}) {
    return showGlassSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DeleteAccountCodeSheet(phone: phone),
    );
  }

  @override
  State<_DeleteAccountCodeSheet> createState() => _DeleteAccountCodeSheetState();
}

class _DeleteAccountCodeSheetState extends State<_DeleteAccountCodeSheet> {
  /// Kod tekshirilmoqda.
  final _busy = BusyCubit();

  @override
  void dispose() {
    _busy.close();
    super.dispose();
  }

  Future<void> _confirm(String code) async {
    _busy.set(true);
    final result = await sl<DeleteAccountUseCase>()(code);
    if (!mounted) return;
    _busy.set(false);
    result.fold(
      (failure) => AppToast.error(context, failure.message),
      (_) => Navigator.of(context).pop(true),
    );
  }

  Future<void> _resend() async {
    final result = await sl<SendDeleteAccountCodeUseCase>()(const NoParams());
    if (!mounted) return;
    result.fold((failure) => AppToast.error(context, failure.message), (_) {});
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<BusyCubit, bool>(
        bloc: _busy,
        builder: (context, loading) => _build(context, loading),
      );

  Widget _build(BuildContext context, bool loading) {
    final local = PhoneUtils.local9(widget.phone);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: OtpCodeView(
          phone: local.length == 9 ? PhoneUtils.pretty(PhoneUtils.toPlus998(local)) : widget.phone,
          length: AppConstants.authOtpLength,
          loading: loading,
          buttonLabel: context.s.deleteAccount,
          onConfirm: _confirm,
          onResend: _resend,
        ),
      ),
    );
  }
}
