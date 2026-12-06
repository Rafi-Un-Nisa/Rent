import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/formatters.dart';
import '../../../../core/constants/validators.dart';
import '../../../../core/theme/colors.dart';
import '../providers/tenant_search_providers.dart';

class TenantNidSearchScreen extends ConsumerStatefulWidget {
  const TenantNidSearchScreen({super.key});

  @override
  ConsumerState<TenantNidSearchScreen> createState() =>
      _TenantNidSearchScreenState();
}

class _TenantNidSearchScreenState
    extends ConsumerState<TenantNidSearchScreen> {
  final _nidCtrl = TextEditingController();
  String? _validationError;
  String _submittedNid = '';

  @override
  void initState() {
    super.initState();
    _submittedNid = ref.read(ownerTenantSearchQueryProvider);
    _nidCtrl.text = _submittedNid;
  }

  @override
  void dispose() {
    _nidCtrl.dispose();
    super.dispose();
  }

  void _search([String? preset]) {
    if (preset != null) {
      _nidCtrl.text = preset;
    }
    final digits = _nidCtrl.text.replaceAll(RegExp(r'\D'), '');
    final err = validateBdNid(digits);
    setState(() {
      _validationError = err;
      _submittedNid = err == null ? digits : '';
    });
    if (err == null) {
      ref.read(ownerTenantSearchQueryProvider.notifier).state = digits;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resultAsync = _submittedNid.isEmpty
        ? null
        : ref.watch(ownerTenantNidLookupProvider(_submittedNid));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Search Tenant by NID'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Verify a prospective tenant by exact 10, 13, or 17 digit Bangladesh NID before sending a lease.',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nidCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Tenant NID / Smart Card Number',
              hintText: 'e.g. 19922695847000182',
              errorText: _validationError,
              prefixIcon: const Icon(Icons.badge_outlined),
              suffixIcon: _nidCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _nidCtrl.clear();
                        ref
                            .read(ownerTenantSearchQueryProvider.notifier)
                            .state = '';
                        setState(() {
                          _validationError = null;
                          _submittedNid = '';
                        });
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _search(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _search(),
              icon: const Icon(Icons.search),
              label: const Text('Lookup Verified Tenant'),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('Demo: 19922695847000182'),
                onPressed: () => _search('19922695847000182'),
              ),
              ActionChip(
                label: const Text('Demo: 19951234567890123'),
                onPressed: () => _search('19951234567890123'),
              ),
              ActionChip(
                label: const Text('Demo: 1234567890'),
                onPressed: () => _search('1234567890'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (resultAsync != null)
            resultAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Text(err.toString()),
              data: (tenant) {
                if (tenant == null) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'No Rentley tenant profile found matching NID $_submittedNid.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: AppColors.navy,
                                  child: Text(
                                    safeInitials(tenant.fullName),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tenant.fullName,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        '${tenant.occupation} • ${tenant.area}',
                                        style: TextStyle(
                                          color: scheme.onSurfaceVariant,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Chip(
                                  avatar: const Icon(
                                    Icons.verified_user,
                                    size: 16,
                                    color: AppColors.greenAccent,
                                  ),
                                  label: Text(
                                    'Trust Score ${tenant.trustScore}/100',
                                  ),
                                ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: Colors.amber,
                                  ),
                                  label: Text('${tenant.avgRating} Avg Rating'),
                                ),
                                Chip(
                                  label: Text(
                                    '${tenant.completedLeases} Completed Leases',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              tenant.endorsementSummary,
                              style: TextStyle(
                                color: scheme.onSurface,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (tenant.completedLeaseRecords.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Completed Leases (${tenant.completedLeaseRecords.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final lease in tenant.completedLeaseRecords)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.greenAccent
                                    .withValues(alpha: 0.14),
                                child: const Icon(
                                  Icons.apartment_rounded,
                                  color: AppColors.greenAccent,
                                ),
                              ),
                              title: Text(
                                lease.propertyTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                'Location: ${lease.location}\nOwner: ${lease.ownerName} • ${lease.periodLabel}',
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                              isThreeLine: true,
                              trailing: lease.depositReturned
                                  ? const Icon(
                                      Icons.verified_outlined,
                                      color: AppColors.greenAccent,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                    ],
                    if (tenant.ownerReviews.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Past Owner Reviews (${tenant.ownerReviews.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final rev in tenant.ownerReviews)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              rev.ownerName,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: scheme.onSurface,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              rev.propertyContext,
                                              style: TextStyle(
                                                color: scheme.onSurfaceVariant,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightBlue
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '★ ${rev.rating.toStringAsFixed(1)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: scheme.onSurface,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '"${rev.comment}"',
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: scheme.onSurface,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    rev.verifiedLabel,
                                    style: const TextStyle(
                                      color: AppColors.greenAccent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
