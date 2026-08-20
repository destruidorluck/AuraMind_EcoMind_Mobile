import 'package:cross_file/cross_file.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/aura_auth_service.dart';

class UserProfileData {
  const UserProfileData({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl = '',
    this.avatarPath = '',
  });

  final String id;
  final String email;
  final String fullName;
  final String avatarUrl;
  final String avatarPath;
}

class UploadedPhoto {
  const UploadedPhoto({
    required this.bucket,
    required this.path,
    required this.url,
    required this.persisted,
  });

  final String bucket;
  final String path;
  final String url;
  final bool persisted;
}

class ProfileSaveResult {
  const ProfileSaveResult._({this.profile, this.error = ''});

  factory ProfileSaveResult.success(UserProfileData profile) {
    return ProfileSaveResult._(profile: profile);
  }

  factory ProfileSaveResult.failure(String error) {
    return ProfileSaveResult._(error: error);
  }

  final UserProfileData? profile;
  final String error;

  bool get success => profile != null;
}

class UserRepository {
  static const String publicAvatarsBucket = 'avatars';
  static const String privatePhotosBucket = 'aura-profile-photos';

  SupabaseClient? get _client => AuraAuthService.client;

  Future<UserProfileData?> loadProfile(User user) async {
    final supabase = _client;
    if (supabase == null) return null;

    final fallbackEmail = user.email?.trim() ?? '';
    final fallbackName = AuraAuthService.displayNameFromUser(user).trim();
    final response = await supabase
        .from('profiles')
        .select('id, email, full_name, avatar_url, avatar_path, updated_at')
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      final created = await saveProfile(
        userId: user.id,
        fullName: fallbackName.isEmpty ? 'Novo usuário' : fallbackName,
        email: fallbackEmail,
      );
      return created.profile;
    }

    return _profileFromRow(
      supabase,
      response,
      fallbackEmail: fallbackEmail,
      fallbackName: fallbackName,
    );
  }

  Future<UploadedPhoto> uploadProfilePhoto({
    required String userId,
    required XFile file,
  }) async {
    if (userId.isEmpty) {
      throw StateError('Usuário não autenticado.');
    }
    final extension = _safeExtension(file);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _uploadPhoto(
      bucket: publicAvatarsBucket,
      path: 'users/$userId/profile/avatar-$timestamp.$extension',
      file: file,
      public: true,
    );
  }

  Future<UploadedPhoto> uploadGroupPhoto({
    required String ownerId,
    required String groupId,
    required XFile file,
  }) {
    if (ownerId.isEmpty || groupId.isEmpty) {
      throw StateError('Grupo ou proprietário inválido.');
    }
    final extension = _safeExtension(file);
    return _uploadPhoto(
      bucket: privatePhotosBucket,
      path: '$ownerId/groups/$groupId/avatar.$extension',
      file: file,
      public: false,
    );
  }

  Future<UploadedPhoto> uploadManagedPhoto({
    required String ownerId,
    required String targetId,
    required XFile file,
  }) {
    if (ownerId.isEmpty || targetId.isEmpty) {
      throw StateError('Perfil gerenciado inválido.');
    }
    final extension = _safeExtension(file);
    return _uploadPhoto(
      bucket: privatePhotosBucket,
      path: '$ownerId/managed/$targetId/avatar.$extension',
      file: file,
      public: false,
    );
  }

  Future<ProfileSaveResult> saveProfile({
    required String userId,
    required String fullName,
    required String email,
    String? avatarUrl,
    String? avatarPath,
  }) async {
    final supabase = _client;
    if (supabase == null || userId.isEmpty) {
      return ProfileSaveResult.failure('Supabase não está disponível.');
    }
    final payload = <String, dynamic>{
      'id': userId,
      'full_name': fullName.trim(),
      if (email.trim().isNotEmpty) 'email': email.trim().toLowerCase(),
      if (avatarUrl?.trim().isNotEmpty == true) 'avatar_url': avatarUrl!.trim(),
      if (avatarPath?.trim().isNotEmpty == true)
        'avatar_path': avatarPath!.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final row = await supabase
          .from('profiles')
          .upsert(payload, onConflict: 'id')
          .select('id, email, full_name, avatar_url, avatar_path, updated_at')
          .single();
      final profile = await _profileFromRow(
        supabase,
        row,
        fallbackEmail: email,
        fallbackName: fullName,
      );
      await _syncAuthMetadata(
        supabase,
        fullName: profile.fullName,
        avatarUrl: profile.avatarUrl,
        avatarPath: profile.avatarPath,
      );
      return ProfileSaveResult.success(profile);
    } on PostgrestException catch (error) {
      return ProfileSaveResult.failure(
        'Não foi possível salvar o perfil: ${error.message}',
      );
    } catch (error) {
      return ProfileSaveResult.failure(
        'Não foi possível confirmar o perfil no Supabase: $error',
      );
    }
  }

  Future<void> deletePhoto({
    required String bucket,
    required String path,
  }) async {
    final supabase = _client;
    if (supabase == null || path.trim().isEmpty) return;
    await supabase.storage.from(bucket).remove([path.trim()]);
  }

  Future<String> createSignedPhotoUrl(String path) async {
    final cleanPath = path.trim();
    final supabase = _client;
    if (supabase == null || cleanPath.isEmpty) return '';
    if (cleanPath.startsWith('users/')) {
      return supabase.storage.from(publicAvatarsBucket).getPublicUrl(cleanPath);
    }
    return supabase.storage
        .from(privatePhotosBucket)
        .createSignedUrl(cleanPath, 60 * 60 * 24 * 7);
  }

  Future<UserProfileData> _profileFromRow(
    SupabaseClient supabase,
    Map<String, dynamic> row, {
    required String fallbackEmail,
    required String fallbackName,
  }) async {
    final metadata =
        supabase.auth.currentUser?.userMetadata ?? const <String, dynamic>{};
    final avatarPath = (row['avatar_path'] ?? metadata['avatar_path'] ?? '')
        .toString()
        .trim();
    var avatarUrl = (row['avatar_url'] ?? metadata['avatar_url'] ?? '')
        .toString()
        .trim();

    if (avatarUrl.isEmpty && avatarPath.isNotEmpty) {
      avatarUrl = await createSignedPhotoUrl(avatarPath);
    }

    final fullName = (row['full_name'] ?? fallbackName).toString().trim();
    return UserProfileData(
      id: (row['id'] ?? supabase.auth.currentUser?.id ?? '').toString(),
      email: (row['email'] ?? fallbackEmail).toString().trim(),
      fullName: fullName.isEmpty ? 'Usuário' : fullName,
      avatarUrl: avatarUrl,
      avatarPath: avatarPath,
    );
  }

  Future<UploadedPhoto> _uploadPhoto({
    required String bucket,
    required String path,
    required XFile file,
    required bool public,
  }) async {
    final supabase = _client;
    if (supabase == null) {
      throw StateError('Supabase não está disponível.');
    }
    final extension = path.split('.').last.toLowerCase();
    final bytes = await file.readAsBytes();
    await supabase.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            cacheControl: '3600',
            contentType: _contentTypeFor(extension),
          ),
        );
    final url = public
        ? supabase.storage.from(bucket).getPublicUrl(path)
        : await supabase.storage
              .from(bucket)
              .createSignedUrl(path, 60 * 60 * 24 * 7);
    return UploadedPhoto(bucket: bucket, path: path, url: url, persisted: true);
  }

  Future<void> _syncAuthMetadata(
    SupabaseClient supabase, {
    required String fullName,
    required String avatarUrl,
    required String avatarPath,
  }) async {
    final current =
        supabase.auth.currentUser?.userMetadata ?? const <String, dynamic>{};
    await supabase.auth.updateUser(
      UserAttributes(
        data: {
          ...current,
          'full_name': fullName,
          if (avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
          if (avatarPath.isNotEmpty) 'avatar_path': avatarPath,
        },
      ),
    );
  }

  String _safeExtension(XFile file) {
    final byName = file.name.split('.').last.toLowerCase();
    if (const {'jpg', 'jpeg', 'png', 'webp'}.contains(byName)) return byName;
    return switch (file.mimeType?.toLowerCase()) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
  }

  String _contentTypeFor(String extension) {
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }
}
