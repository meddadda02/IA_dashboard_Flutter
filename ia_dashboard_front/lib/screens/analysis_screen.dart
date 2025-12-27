import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/file_model.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class AnalysisScreen extends StatefulWidget {
  final int fileId;

  AnalysisScreen({required this.fileId});

  @override
  _AnalysisScreenState createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final ApiService _apiService = ApiService();
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 0);
  final NumberFormat _numberFormat = NumberFormat.decimalPattern('fr_FR');
  
  FileModel? _file;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final response = await _apiService.getFileDetails(widget.fileId);
      if (response.statusCode == 200) {
        setState(() {
          _file = FileModel.fromJson(jsonDecode(response.body));
        });
      }
    } catch (e) {
      print('Fetch details error: $e');
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
      );
    }

    if (_file == null) {
      return Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: Text('Erreur lors du chargement', style: TextStyle(color: Colors.white))),
      );
    }

    final dynamic analysis = _file!.analysis;
    if (analysis == null) {
      return Scaffold(
        backgroundColor: Color(0xFF0F172A),
        appBar: AppBar(title: Text(_file!.name), backgroundColor: Colors.transparent),
        body: Center(child: Text('Aucune donnée d\'analyse.', style: TextStyle(color: Colors.white70))),
      );
    }

    final double revenue = (analysis['total_revenue'] ?? 0).toDouble();
    final int transactions = (analysis['total_transactions'] ?? 0).toInt();
    final double growth = (analysis['growth_rate'] ?? 0).toDouble();
    final double forecast = (analysis['sales_forecast'] ?? 0).toDouble();
    final String analysisText = analysis['analysis_text'] ?? "";
    
    final Map<String, dynamic> revenueByRegion = analysis['revenue_by_region'] is Map ? analysis['revenue_by_region'] : {};
    final Map<String, dynamic> revenueByCategory = analysis['revenue_by_category'] is Map ? analysis['revenue_by_category'] : {};

    final size = MediaQuery.of(context).size;
    final bool isWide = size.width > 1200;
    final bool isMedium = size.width > 800;

    return Scaffold(
      backgroundColor: Color(0xFF0F172A),
      appBar: AppBar(
        title: Text(_file!.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Color(0xFF1E293B),
        elevation: 0,
        leading: BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: isWide ? 60 : 20, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPIs Section - Standard Horizontal Cards
            _buildSectionHeader('INDICATEURS DE PERFORMANCE', Icons.speed_rounded, Colors.blueAccent),
            SizedBox(height: 24),
            _buildKPIGrid(isWide, isMedium, revenue, transactions, growth, forecast),
            
            SizedBox(height: 48),
            
            // Visualizations - Large Informative Squares
            _buildSectionHeader('VISUALISATION DES DONNÉES', Icons.insert_chart_rounded, Colors.purpleAccent),
            SizedBox(height: 24),
            _buildChartsGrid(isWide, isMedium, revenueByRegion, revenueByCategory),
            
            SizedBox(height: 48),
            
            // AI Analysis - Structured Report Blocks
            _buildSectionHeader('RAPPORT D\'INTELLIGENCE ARTIFICIELLE', Icons.psychology_rounded, Colors.orangeAccent),
            SizedBox(height: 24),
            _buildAIAnalysisGrid(isWide, isMedium, analysisText),
            
            SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 16),
        Text(title, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(width: 24),
        Expanded(child: Divider(color: Colors.white.withOpacity(0.05), thickness: 1)),
      ],
    );
  }

  Widget _buildKPIGrid(bool isWide, bool isMedium, double revenue, int count, double growth, double forecast) {
    int crossAxisCount = isWide ? 4 : (isMedium ? 2 : 1);
    double aspectRatio = isWide ? 2.8 : 2.5; // Make KPIs more horizontal
    
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: aspectRatio,
      children: [
        _buildKPISquare('Chiffre d\'Affaire', _currencyFormat.format(revenue), Icons.euro_rounded, Colors.blueAccent, 'Global'),
        _buildKPISquare('Volume Ventes', _numberFormat.format(count), Icons.shopping_basket_rounded, Colors.purpleAccent, 'Transactions'),
        _buildKPISquare('Taux Croissance', '${growth.toStringAsFixed(1)}%', Icons.auto_graph_rounded, Colors.greenAccent, 'Historique'),
        _buildKPISquare('Prévision Finale', _currencyFormat.format(forecast), Icons.rocket_launch_rounded, Colors.orangeAccent, '12 mois'),
      ],
    );
  }

  Widget _buildChartsGrid(bool isWide, bool isMedium, Map<String, dynamic> regions, Map<String, dynamic> categories) {
    int crossAxisCount = isMedium ? 2 : 1;
    double aspectRatio = isWide ? 1.6 : 1.3; // Allow more height for charts
    
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: aspectRatio,
      children: [
        _buildChartSquare('Ventes par Région', regions, Colors.blueAccent),
        _buildChartSquare('Ventes par Catégorie', categories, Colors.purpleAccent),
      ],
    );
  }

  Widget _buildAIAnalysisGrid(bool isWide, bool isMedium, String text) {
    if (text.isEmpty) return Center(child: Text('Aucun rapport généré.'));
    
    final List<Map<String, String>> sections = [];
    final blocks = text.split('\n\n');
    for (var b in blocks) {
      if (b.trim().isEmpty) continue;
      final lines = b.trim().split('\n');
      if (lines.length >= 2) {
        sections.add({'title': lines[0], 'body': lines.skip(1).join('\n')});
      } else {
        sections.add({'title': 'Information', 'body': b.trim()});
      }
    }

    int crossAxisCount = isWide ? 3 : (isMedium ? 2 : 1);
    double aspectRatio = isWide ? 1.4 : 1.2; // Optimized for text blocks

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: aspectRatio,
      ),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final sec = sections[index];
        return _buildAITextSquare(sec['title']!, sec['body']!);
      },
    );
  }

  Widget _buildKPISquare(String title, String value, IconData icon, Color color, String sub) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                SizedBox(height: 2),
                Text(sub, style: TextStyle(color: Color(0xFF475569), fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSquare(String title, Map<String, dynamic> data, Color color) {
    final top5 = (data.entries.toList()..sort((a,b) => (b.value as num).compareTo(a.value as num))).take(5).toList();

    return Container(
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 40),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: top5.isEmpty ? 100 : top5.map((e) => (e.value as num).toDouble()).reduce((a,b) => a > b ? a : b) * 1.2,
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (v, m) {
                        int i = v.toInt();
                        if (i >= 0 && i < top5.length) return Padding(padding: const EdgeInsets.only(top: 8), child: Text(top5[i].key, style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w500)));
                        return Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(top5.length, (i) => BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (top5[i].value as num).toDouble(), 
                      color: color, 
                      width: 40, // Wider bars
                      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                      backDrawRodData: BackgroundBarChartRodData(show: true, toY: 100, color: Colors.white.withOpacity(0.01)),
                    )
                  ],
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAITextSquare(String title, String body) {
    return Container(
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.1)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
            child: Text(title.toUpperCase(), style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
          ),
          SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                body,
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 14, height: 1.6, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
