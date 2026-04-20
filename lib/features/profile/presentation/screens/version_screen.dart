import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_version_info.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class VersionScreen extends StatelessWidget {
  const VersionScreen({super.key});

  Widget _tile({
    required String label,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6E8EE)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF232736),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF11131A),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.version,
          style: const TextStyle(
            color: Color(0xFF12131A),
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF252732)),
      ),
      body: SafeArea(
        child: FutureBuilder<AppVersionInfo>(
          future: AppVersionInfo.load(),
          builder: (context, snapshot) {
            final versionInfo = snapshot.data ??
                const AppVersionInfo(
                  appName: 'Feynman AI',
                  version: '-',
                  buildNumber: '-',
                  releaseChannelLabel: 'Closed Test',
                );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              child: Column(
                children: [
                  _tile(
                    label: context.l10n.appVersion,
                    value: versionInfo.versionLabel,
                  ),
                  const SizedBox(height: 10),
                  _tile(
                    label: context.l10n.buildNumber,
                    value: versionInfo.buildLabel,
                  ),
                  const SizedBox(height: 10),
                  _tile(
                    label: context.l10n.releaseChannel,
                    value: versionInfo.releaseChannelLabel,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE6E8EE)),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '${context.l10n.changelogPreview}\n\n'
                      '- ${context.l10n.changelogLineOne}\n'
                      '- ${context.l10n.changelogLineTwo}\n'
                      '- ${context.l10n.changelogLineThree}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF2A2D38),
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(context.l10n.noUpdatesAvailable)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F343C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        context.l10n.checkForUpdates,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
