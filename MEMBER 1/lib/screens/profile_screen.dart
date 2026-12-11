import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/auth_error_banner.dart';

/// Displays and edits the authenticated user's Firestore profile (`users/<uid>`),
/// falling back to uppercase initials when the photo URL is missing or fails to load.
class ProfileScreen extends StatefulWidget {
  final String uid;
  final String fallbackEmail;
  final AuthServiceBase authService;
  final ProfileServiceBase profileService;

  const ProfileScreen({
    super.key,
    required this.uid,
    required this.fallbackEmail,
    required this.authService,
    required this.profileService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _photoUrlController = TextEditingController();

  bool _initializedFields = false;
  bool _saving = false;
  bool _signingOut = false;
  bool _imageFailed = false;
  String _lastAttemptedPhotoUrl = '';

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await widget.profileService.updateProfile(
        uid: widget.uid,
        name: _nameController.text,
        photoUrl: _photoUrlController.text,
        fallbackEmail: widget.fallbackEmail,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _imageFailed = false;
        _lastAttemptedPhotoUrl = _photoUrlController.text.trim();
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } on ProfileException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Unable to update profile.')),
        );
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await widget.authService.signOut();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Unable to sign out. Please try again.')),
        );
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Widget _buildAvatar(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final url = profile.photoUrl.trim();

    if (url != _lastAttemptedPhotoUrl) {
      _lastAttemptedPhotoUrl = url;
      _imageFailed = false;
    }

    final showNetworkImage = url.isNotEmpty && !_imageFailed;

    return CircleAvatar(
      radius: 44,
      backgroundColor: colors.primaryContainer,
      backgroundImage: showNetworkImage ? NetworkImage(url) : null,
      onBackgroundImageError: showNetworkImage
          ? (_, _) {
              if (mounted && !_imageFailed) {
                setState(() => _imageFailed = true);
              }
            }
          : null,
      child: showNetworkImage
          ? null
          : Text(
              profile.initials,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signingOut ? null : _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
          stream: widget.profileService.watchProfile(widget.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData &&
                !snapshot.hasError) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data;
            if (data != null && !_initializedFields) {
              _nameController.text = data.name;
              _photoUrlController.text = data.photoUrl;
              _initializedFields = true;
            }

            final profile = data ??
                UserProfile(
                  uid: widget.uid,
                  name: _nameController.text,
                  email: widget.fallbackEmail,
                  photoUrl: _photoUrlController.text,
                  createdAt: DateTime.now(),
                );

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (snapshot.hasError) ...[
                      const AuthErrorBanner(
                        message:
                            'Could not load profile from Firestore. You can still update your details or sign out.',
                      ),
                      const SizedBox(height: 16),
                    ],
                    Center(child: _buildAvatar(context, profile)),
                    const SizedBox(height: 12),
                    Text(
                      profile.name.isEmpty ? 'Student' : profile.name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email.isEmpty
                          ? widget.fallbackEmail
                          : profile.email,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Member since ${_formatDate(profile.createdAt)}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            enabled: !_saving && !_signingOut,
                            decoration: const InputDecoration(
                              labelText: 'Display Name',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Name is required.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _photoUrlController,
                            enabled: !_saving && !_signingOut,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: 'Photo URL',
                              hintText: 'https://example.com/photo.jpg',
                              prefixIcon: Icon(Icons.image_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed:
                                (_saving || _signingOut) ? null : _saveProfile,
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(_saving ? 'Saving...' : 'Save Profile'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _signingOut ? null : _signOut,
                      icon: _signingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.logout),
                      label: Text(_signingOut ? 'Signing Out...' : 'Sign Out'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
