import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/file_model.dart';
import 'analysis_screen.dart';

enum DashboardView { main, admin }

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  List<FileModel> _files = [];
  bool _isLoading = true;
  DashboardView _currentView = DashboardView.main;

  // Admin state
  List<dynamic> _allUsers = [];
  Map<String, dynamic> _adminStats = {};
  bool _isAdminLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchFiles();
  }

  Future<void> _fetchFiles() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.getUserFiles();
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _files = data.map((json) => FileModel.fromJson(json)).toList();
        });
      }
    } catch (e) {
      print('Fetch files error: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _fetchAdminData() async {
    setState(() => _isAdminLoading = true);
    try {
      final usersRes = await _apiService.getAllUsers();
      final statsRes = await _apiService.getAdminStats();
      
      if (usersRes.statusCode == 200 && statsRes.statusCode == 200) {
        setState(() {
          _allUsers = jsonDecode(usersRes.body);
          _adminStats = jsonDecode(statsRes.body);
        });
      }
    } catch (e) {
      print('Fetch admin data error: $e');
    }
    setState(() => _isAdminLoading = false);
  }

  Future<void> _deleteUser(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Color(0xFF1E293B),
        title: Text('Confirmer la suppression', style: TextStyle(color: Colors.white)),
        content: Text('Voulez-vous vraiment supprimer cet utilisateur ?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Supprimer', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirm == true) {
      final res = await _apiService.deleteUser(id);
      if (res.statusCode == 200) _fetchAdminData();
    }
  }

  Future<void> _changeRole(int id, String currentRole) async {
    final newRole = currentRole == 'ROLE_ADMIN' ? 'ROLE_USER' : 'ROLE_ADMIN';
    final res = await _apiService.changeUserRole(id, newRole);
    if (res.statusCode == 200) _fetchAdminData();
  }

  Future<void> _uploadFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'json', 'xlsx'],
    );

    if (result != null) {
      final bytes = result.files.first.bytes;
      if (bytes != null) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Center(
            child: Container(
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   CircularProgressIndicator(color: Colors.blueAccent),
                   SizedBox(height: 24),
                   Text('Analyse IA en cours...', style: TextStyle(color: Colors.white, decoration: TextDecoration.none, fontSize: 16)),
                ],
              ),
            ),
          ),
        );
        
        try {
          final response = await _apiService.uploadFile(bytes, result.files.first.name);
          Navigator.pop(context);
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            _fetchFiles();
            Navigator.push(context, MaterialPageRoute(builder: (_) => AnalysisScreen(fileId: data['fileId'])));
          }
        } catch (e) {
          Navigator.pop(context);
        }
      }
    }
  }

  void _handleLogout(AuthProvider auth) {
    // Navigate back to root to ensure we don't have overlapping routes
    Navigator.of(context).popUntil((route) => route.isFirst);
    auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;
    final bool isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: Color(0xFF0F172A),
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(authProvider),
          Expanded(
            child: Column(
              children: [
                _buildHeader(authProvider, isDesktop),
                Expanded(
                  child: _currentView == DashboardView.main 
                    ? _buildMainContent(isDesktop) 
                    : _buildAdminContent(isDesktop),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(AuthProvider auth) {
    return Container(
      width: 280,
      color: Color(0xFF1E293B),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(32),
            child: Row(
              children: [
                Icon(Icons.auto_graph_rounded, color: Colors.blueAccent, size: 32),
                SizedBox(width: 12),
                Text('IA DASHBOARD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.5)),
              ],
            ),
          ),
          SizedBox(height: 20),
          _sidebarItem(Icons.dashboard_rounded, 'Tableau de bord', _currentView == DashboardView.main, () {
            setState(() => _currentView = DashboardView.main);
          }),
          if (auth.isAdmin)
            _sidebarItem(Icons.admin_panel_settings_rounded, 'Administration', _currentView == DashboardView.admin, () {
              setState(() => _currentView = DashboardView.admin);
              _fetchAdminData();
            }),
          Spacer(),
          _logoutButton(auth),
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String label, bool active, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: active ? Colors.blueAccent.withOpacity(0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icon, color: active ? Colors.blueAccent : Color(0xFF94A3B8), size: 22),
                SizedBox(width: 16),
                Text(label, style: TextStyle(color: active ? Colors.white : Color(0xFF94A3B8), fontWeight: active ? FontWeight.bold : FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _logoutButton(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleLogout(auth),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.08), 
              borderRadius: BorderRadius.circular(12), 
              border: Border.all(color: Colors.redAccent.withOpacity(0.2))
            ),
            child: Row(
              children: [
                Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                SizedBox(width: 12),
                Text('Déconnexion', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(color: Color(0xFF1E293B), border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05)))),
      child: Row(
        children: [
          if (!isDesktop) ...[
             IconButton(icon: Icon(Icons.menu, color: Colors.white), onPressed: () {}),
             SizedBox(width: 8),
             Text('IA DASHBOARD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
             Spacer(),
          ],
          if (isDesktop) Text(_currentView == DashboardView.main ? 'Vue d\'ensemble' : 'Gestion des Utilisateurs', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          if (isDesktop) Spacer(),
          CircleAvatar(backgroundColor: Colors.blueAccent.withOpacity(0.1), child: Icon(Icons.person, color: Colors.blueAccent, size: 20)),
          SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(auth.isAdmin ? 'Administrateur' : 'Utilisateur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
               Material(
                 color: Colors.transparent,
                 child: InkWell(
                   onTap: () => _handleLogout(auth),
                   child: Text('Déconnexion', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.w900, decoration: TextDecoration.underline)),
                 ),
               ),
            ],
          ),
          if (isDesktop) SizedBox(width: 32),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 40 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroSection(),
          SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Analyses Récentes', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              IconButton(icon: Icon(Icons.refresh, color: Colors.blueAccent), onPressed: _fetchFiles),
            ],
          ),
          SizedBox(height: 32),
          _isLoading ? Center(child: CircularProgressIndicator()) : _buildFilesGrid(isDesktop),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF1E40AF)]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.2), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Prêt pour une nouvelle analyse ?', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
          SizedBox(height: 12),
          Text('Uploadez vos fichiers et laissez l\'IA transformer vos données en stratégies.', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 16)),
          SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _uploadFile,
            icon: Icon(Icons.add_to_photos_rounded),
            label: Text('NOUVELLE ANALYSE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Color(0xFF2563EB),
              padding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilesGrid(bool isDesktop) {
    if (_files.isEmpty) return Center(child: Text('Aucun fichier déposé.', style: TextStyle(color: Colors.white24)));
    
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: _files.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 1,
        childAspectRatio: 3.5,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemBuilder: (context, index) {
        final f = _files[index];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AnalysisScreen(fileId: f.id))),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.05))),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: Colors.blueAccent.withOpacity(0.1), child: Icon(Icons.description_rounded, color: Colors.blueAccent, size: 20)),
                SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(f.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                  Text(f.type.toUpperCase(), style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                ])),
                Icon(Icons.chevron_right, color: Colors.white24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminContent(bool isDesktop) {
    if (_isAdminLoading) return Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 40 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAdminStatsRow(),
          SizedBox(height: 48),
          Text('Liste des utilisateurs', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 24),
          _buildUsersTable(isDesktop),
        ],
      ),
    );
  }

  Widget _buildAdminStatsRow() {
    return Row(
      children: [
        _adminStatCard('Utilisateurs', _adminStats['totalUsers']?.toString() ?? '0', Icons.people_outline, Colors.blueAccent),
        SizedBox(width: 20),
        _adminStatCard('Administrateurs', _adminStats['adminUsers']?.toString() ?? '0', Icons.admin_panel_settings_outlined, Colors.purpleAccent),
        SizedBox(width: 20),
        _adminStatCard('Statut Système', 'Opérationnel', Icons.check_circle_outline, Colors.greenAccent),
      ],
    );
  }

  Widget _adminStatCard(String label, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: color.withOpacity(0.1))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 16),
            Text(val, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTable(bool isDesktop) {
    return Container(
      decoration: BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: ListView.separated(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: _allUsers.length,
        separatorBuilder: (context, index) => Divider(color: Colors.white.withOpacity(0.05), height: 1),
        itemBuilder: (context, index) {
          final u = _allUsers[index];
          final bool isAdmin = u['role'] == 'ROLE_ADMIN';
          return ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 32, vertical: 8),
            leading: CircleAvatar(backgroundColor: isAdmin ? Colors.purpleAccent.withOpacity(0.1) : Colors.blueAccent.withOpacity(0.1), child: Text(u['username'][0].toUpperCase(), style: TextStyle(color: isAdmin ? Colors.purpleAccent : Colors.blueAccent, fontWeight: FontWeight.bold))),
            title: Text(u['username'], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('Analyses effectuées : ${u['analysisCount'] ?? 0}', style: TextStyle(color: Colors.white38, fontSize: 12)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => _changeRole(u['id'], u['role']),
                  icon: Icon(isAdmin ? Icons.person_outline : Icons.admin_panel_settings_outlined, size: 18),
                  label: Text(isAdmin ? 'Retrograder' : 'Promouvoir'),
                  style: TextButton.styleFrom(foregroundColor: isAdmin ? Colors.blueAccent : Colors.purpleAccent),
                ),
                SizedBox(width: 12),
                IconButton(icon: Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _deleteUser(u['id'])),
              ],
            ),
          );
        },
      ),
    );
  }
}
