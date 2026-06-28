import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _status = 'Idle';
  bool _isLoading = false;
  Map<String, dynamic>? _healthDetails;
  String? _errorMessage;

  Future<void> _checkBackendHealth() async {
    setState(() {
      _isLoading = true;
      _status = 'Connecting...';
      _errorMessage = null;
      _healthDetails = null;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/health');
      
      setState(() {
        _isLoading = false;
        if (response.statusCode == 200) {
          _status = 'Connected';
          _healthDetails = response.data as Map<String, dynamic>;
        } else {
          _status = 'Degraded';
          _healthDetails = response.data as Map<String, dynamic>;
        }
      });
    } on DioException catch (e) {
      setState(() {
        _isLoading = false;
        _status = 'Failed';
        _errorMessage = e.message ?? 'Unknown connection error';
        if (e.response != null) {
          _errorMessage = '${e.message}\nResponse: ${e.response?.data}';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _status = 'Failed';
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authState = ref.watch(authControllerProvider);
    
    String userName = 'User';
    if (authState is Authenticated) {
      userName = authState.user.fullName ?? authState.user.email.split('@')[0];
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surface,
              colorScheme.primary.withOpacity(0.08),
              colorScheme.secondary.withOpacity(0.12),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top User Profile Bar
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colorScheme.primary.withOpacity(0.1),
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $userName 👋',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Companion Active',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout_rounded),
                      tooltip: 'Log Out',
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).logout();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Spacer(flex: 1),
                
                // LearnMate AI Logo Placeholder/Hero Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 64,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Title with custom Outfit typography
                Text(
                  'LearnMate AI',
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your Personalized Learning Companion',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                
                const Spacer(flex: 1),

                // Healthcheck Card
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colorScheme.surface,
                          colorScheme.surface.withOpacity(0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Backend Integration Status',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            const Spacer(),
                            _buildStatusBadge(),
                          ],
                        ),
                        const Divider(height: 24),
                        
                        // Dynamic details
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: CircularProgressIndicator(),
                          )
                        else if (_status == 'Connected' || _status == 'Degraded')
                          _buildDetailsPanel()
                        else if (_status == 'Failed')
                          _buildErrorPanel()
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Text(
                              'Establish integration verification by clicking "Test Connection" below.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),

                        const SizedBox(height: 16),
                        
                        // Run test button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _checkBackendHealth,
                            child: _isLoading 
                              ? const SizedBox(
                                  height: 20, 
                                  width: 20, 
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                                )
                              : const Text('Test Connection'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 2),
                
                // Footer
                Text(
                  'Architecture Milestone 1 Baseline',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: colorScheme.onSurface.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color badgeColor = Colors.grey;
    String badgeText = 'Unknown';

    switch (_status) {
      case 'Idle':
        badgeColor = Colors.blueGrey;
        badgeText = 'IDLE';
        break;
      case 'Connecting...':
        badgeColor = Colors.orange;
        badgeText = 'TESTING';
        break;
      case 'Connected':
        badgeColor = const Color(0xFF10B981); // Emerald Green
        badgeText = 'ONLINE';
        break;
      case 'Degraded':
        badgeColor = Colors.amber;
        badgeText = 'DEGRADED';
        break;
      case 'Failed':
        badgeColor = const Color(0xFFEF4444); // Red
        badgeText = 'OFFLINE';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor, width: 1.5),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          color: badgeColor,
          fontWeight: FontWeight.bold,
          fontSize: 11,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDetailsPanel() {
    final isDegraded = _status == 'Degraded';
    const healthyColor = Color(0xFF10B981); // Premium Emerald Green
    
    return Column(
      children: [
        _buildDetailRow(
          'API Status', 
          isDegraded ? 'Degraded' : 'Healthy', 
          isDegraded ? Colors.amber : healthyColor
        ),
        const SizedBox(height: 8),
        _buildDetailRow(
          'Database Status', 
          _healthDetails?['details']?['database']?.toString().toUpperCase() ?? 'UNKNOWN',
          _healthDetails?['details']?['database'] == 'healthy' ? healthyColor : Colors.red
        ),
        const SizedBox(height: 8),
        _buildDetailRow(
          'Redis Status', 
          _healthDetails?['details']?['redis']?.toString().toUpperCase() ?? 'UNKNOWN',
          _healthDetails?['details']?['redis'] == 'healthy' ? healthyColor : Colors.red
        ),
      ],
    );
  }

  Widget _buildErrorPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Text(
        _errorMessage ?? 'Unknown connectivity error occurred.',
        style: const TextStyle(
          color: Color(0xFFEF4444),
          fontSize: 13,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color statusColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: statusColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
