import 'package:flutter/material.dart';
import '../core/theme.dart';

enum SkillShareTagStyle { mint, blue, rose }

class SkillShareTag {
  final String label;
  final SkillShareTagStyle style;

  const SkillShareTag(this.label, this.style);

  Color get backgroundColor {
    switch (style) {
      case SkillShareTagStyle.mint:
        return SkillShareColors.tagMintBg;
      case SkillShareTagStyle.blue:
        return SkillShareColors.tagBlueBg;
      case SkillShareTagStyle.rose:
        return SkillShareColors.tagRoseBg;
    }
  }

  Color get textColor {
    switch (style) {
      case SkillShareTagStyle.mint:
        return SkillShareColors.tagMintText;
      case SkillShareTagStyle.blue:
        return SkillShareColors.tagBlueText;
      case SkillShareTagStyle.rose:
        return SkillShareColors.tagRoseText;
    }
  }
}

class SkillShareJob {
  final String id;
  final String title;
  final String clientName;
  final String initials;
  final double rating;
  final int impressions;
  final String budgetDisplay;
  final double budgetAmount;
  final bool isNegotiable;
  final String location;
  final String category;
  final String urgency;
  final bool isVerifiedClient;
  final String summary;
  final String postedAgo;
  final int matchedProsCount;
  final List<SkillShareTag> tags;
  final List<String> scopeOfWork;
  final List<String> requirements;
  final Color avatarBg;
  final Color avatarFg;
  final String? rawStatus;
  final String? clientId;

  const SkillShareJob({
    required this.id,
    required this.title,
    required this.clientName,
    required this.initials,
    required this.rating,
    required this.impressions,
    required this.budgetDisplay,
    required this.budgetAmount,
    required this.isNegotiable,
    required this.location,
    required this.category,
    required this.urgency,
    required this.isVerifiedClient,
    required this.summary,
    required this.postedAgo,
    required this.matchedProsCount,
    required this.tags,
    required this.scopeOfWork,
    required this.requirements,
    required this.avatarBg,
    required this.avatarFg,
    this.rawStatus,
    this.clientId,
  });

  factory SkillShareJob.fromJson(Map<String, dynamic> json) {
    final client = json['clientId'];
    final clientIdStr = client is Map
        ? (client['_id'] ?? client['id'])?.toString()
        : client?.toString();
    final clientName = client is Map
        ? (client['name']?.toString().trim().isNotEmpty == true
            ? client['name'].toString().trim()
            : 'SkillShare Client')
        : (json['client']?.toString().trim().isNotEmpty == true
            ? json['client'].toString().trim()
            : 'SkillShare Client');

    final nameParts = clientName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final initials = nameParts.length >= 2
        ? '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase()
        : (nameParts.isNotEmpty
            ? nameParts.first.substring(0, nameParts.first.length >= 2 ? 2 : 1).toUpperCase()
            : 'SS');

    final budgetRaw = json['budget']?.toString().trim() ?? '';
    final numericString = budgetRaw.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsedBudget = double.tryParse(numericString) ?? 0.0;
    final budgetDisplay = budgetRaw.isEmpty
        ? 'Negotiable'
        : (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw');

    final skills = (json['requiredSkills'] as List? ?? [])
        .map((s) => s.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final category = (json['category']?.toString().trim().isNotEmpty == true)
        ? json['category'].toString().trim()
        : (skills.isNotEmpty ? skills.first : 'General');

    final status = json['status']?.toString() ?? 'pending_admin';
    final location = (json['location']?.toString().trim().isNotEmpty == true)
        ? json['location'].toString().trim()
        : 'Cagayan de Oro';
    final description = (json['description']?.toString().trim().isNotEmpty == true)
        ? json['description'].toString().trim()
        : 'Repair and service request posted on SkillShare.';

    final createdAtStr = json['createdAt']?.toString();
    final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;
    String postedAgo = 'Recently posted';
    if (createdAt != null) {
      final diff = DateTime.now().toUtc().difference(createdAt.toUtc());
      if (diff.inMinutes < 1) {
        postedAgo = 'Just now';
      } else if (diff.inHours < 1) {
        postedAgo = 'Posted ${diff.inMinutes}m ago';
      } else if (diff.inDays < 1) {
        postedAgo = 'Posted ${diff.inHours}h ago';
      } else {
        postedAgo = 'Posted ${diff.inDays}d ago';
      }
    }

    final tags = <SkillShareTag>[
      SkillShareTag(category, SkillShareTagStyle.blue),
      for (final skill in skills.take(2))
        SkillShareTag(skill, SkillShareTagStyle.mint),
    ];

    final applicantsCount = (json['applicants'] as List? ?? []).length;

    return SkillShareJob(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title']?.toString() ?? 'Repair Job',
      clientName: clientName,
      initials: initials,
      rating: 4.8,
      impressions: applicantsCount + 1,
      budgetDisplay: budgetDisplay,
      budgetAmount: parsedBudget,
      isNegotiable: budgetRaw.isEmpty || budgetRaw.toLowerCase().contains('neg'),
      location: location,
      category: category,
      urgency: json['urgency']?.toString() ?? 'This Week',
      isVerifiedClient: true,
      summary: description,
      postedAgo: postedAgo,
      matchedProsCount: applicantsCount,
      tags: tags,
      scopeOfWork: [description],
      requirements: skills.isNotEmpty
          ? skills.map((s) => 'Experience with $s').toList()
          : ['Reliable and punctual service'],
      avatarBg: SkillShareColors.tagBlueBg,
      avatarFg: SkillShareColors.tagBlueText,
      rawStatus: status,
      clientId: clientIdStr,
    );
  }
}

class SkillSharePosting {
  final String id;
  final String title;
  final String clientName;
  final String location;
  final String submittedDate;
  String status; // 'Pending' | 'Approved' | 'Rejected'
  final SkillShareJob? linkedJob;

  SkillSharePosting({
    required this.id,
    required this.title,
    required this.clientName,
    required this.location,
    required this.submittedDate,
    required this.status,
    this.linkedJob,
  });
}

final List<SkillShareJob> sampleSkillShareJobs = [
  const SkillShareJob(
    id: 'cross-circuit',
    title: 'Cross Circuit — Residential Wiring Repair',
    clientName: 'Elena Reyes',
    initials: 'ER',
    rating: 4.8,
    impressions: 6,
    budgetDisplay: '\$75 – \$120 (Negotiable)',
    budgetAmount: 95,
    isNegotiable: true,
    location: 'Dapitan',
    category: 'Electrical',
    urgency: 'Urgent',
    isVerifiedClient: true,
    summary:
        'Need licensed electrician to inspect main circuit breaker panel, trace cross-circuit wiring fault, and replace two 20A outlets.',
    postedAgo: '2 hours ago',
    matchedProsCount: 3,
    avatarBg: SkillShareColors.tagBlueBg,
    avatarFg: SkillShareColors.tagBlueText,
    tags: [
      SkillShareTag('Electrical', SkillShareTagStyle.mint),
      SkillShareTag('Wiring', SkillShareTagStyle.blue),
      SkillShareTag('Urgent', SkillShareTagStyle.rose),
      SkillShareTag('Verified Client', SkillShareTagStyle.mint),
    ],
    scopeOfWork: [
      'Inspect the 100A main breaker panel and identify the cross-circuit fault on the kitchen branch.',
      'Trace continuity and isolate shared neutral connections causing breaker trips.',
      'Replace two damaged 20A duplex receptacles with grounded GFCI outlets.',
      'Test load balance, verify proper earthing, and provide a post-repair safety checklist.',
      'Clean up work area and confirm all kitchen appliances operate normally.',
    ],
    requirements: [
      'PRC Master Electrician license or 2+ years of verified residential wiring experience.',
      'Must bring calibrated multimeter, circuit tracer, and insulated hand tools.',
      'Available for same-day or next-morning site visit in Dapitan.',
      'Clear communication on upfront parts cost before replacement.',
    ],
  ),
  const SkillShareJob(
    id: 'site-supervisor',
    title: 'Site Construction Supervisor',
    clientName: 'Marco Villanueva',
    initials: 'MV',
    rating: 4.9,
    impressions: 18,
    budgetDisplay: '\$45 / hr (\$220 Est.)',
    budgetAmount: 220,
    isNegotiable: false,
    location: 'Cagayan de Oro',
    category: 'Site Supervision',
    urgency: 'This Week',
    isVerifiedClient: true,
    summary:
        'Oversee residential two-story renovation, coordinate multi-trade crews (masonry, electrical, plumbing), and sign off daily safety checks.',
    postedAgo: '1 day ago',
    matchedProsCount: 5,
    avatarBg: SkillShareColors.tagMintBg,
    avatarFg: SkillShareColors.tagMintText,
    tags: [
      SkillShareTag('Site Supervision', SkillShareTagStyle.blue),
      SkillShareTag('Renovation', SkillShareTagStyle.mint),
      SkillShareTag('Multi-Trade', SkillShareTagStyle.rose),
    ],
    scopeOfWork: [
      'Review structural framing and renovation blueprints with the homeowner.',
      'Schedule daily milestones for electrical, plumbing, and finishing subcontractors.',
      'Perform morning PPE and site safety inspections.',
    ],
    requirements: [
      '5+ years of residential site supervision experience.',
      'Strong blueprint reading and multi-trade crew scheduling skills.',
    ],
  ),
  const SkillShareJob(
    id: 'kitchen-sink',
    title: 'Kitchen Sink Leak & P-Trap Replacement',
    clientName: 'Carmen Bautista',
    initials: 'CB',
    rating: 4.7,
    impressions: 11,
    budgetDisplay: '\$75 Fixed Estimate',
    budgetAmount: 75,
    isNegotiable: false,
    location: 'Cagayan de Oro',
    category: 'Plumbing',
    urgency: 'This Week',
    isVerifiedClient: true,
    summary:
        'Under-sink PVC drain pipe is dripping continuously when dishwasher drains. Replacement seals and P-trap needed.',
    postedAgo: '3 days ago',
    matchedProsCount: 4,
    avatarBg: SkillShareColors.tagRoseBg,
    avatarFg: SkillShareColors.tagRoseText,
    tags: [
      SkillShareTag('Plumbing', SkillShareTagStyle.mint),
      SkillShareTag('Pipe Repair', SkillShareTagStyle.blue),
      SkillShareTag('Verified Client', SkillShareTagStyle.mint),
    ],
    scopeOfWork: [
      'Disassemble leaking under-sink PVC P-trap and tailpiece.',
      'Install new 1-1/2" PVC trap assembly, slip nuts, and washers.',
      'Pressure-test dishwasher drain cycle for leaks.',
    ],
    requirements: [
      'Experienced residential plumber with PVC fitting tools.',
      'Bring spare washers and pipe sealant.',
    ],
  ),
  const SkillShareJob(
    id: 'cabinet-hinge',
    title: 'Custom Cabinet Hinge & Frame Restoration',
    clientName: 'Rafael Mendoza',
    initials: 'RM',
    rating: 5.0,
    impressions: 9,
    budgetDisplay: '\$140 – \$180',
    budgetAmount: 160,
    isNegotiable: false,
    location: 'Dapitan',
    category: 'Carpentry',
    urgency: 'Flexible',
    isVerifiedClient: true,
    summary:
        'Re-align four solid wood pantry doors, install soft-close concealed hinges, and sand/varnish lower trim frame.',
    postedAgo: '5 days ago',
    matchedProsCount: 2,
    avatarBg: SkillShareColors.tagBlueBg,
    avatarFg: SkillShareColors.tagBlueText,
    tags: [
      SkillShareTag('Carpentry', SkillShareTagStyle.rose),
      SkillShareTag('Cabinetry', SkillShareTagStyle.blue),
      SkillShareTag('Flexible', SkillShareTagStyle.mint),
    ],
    scopeOfWork: [
      'Remove worn European hinges and fill stripped screw holes with hardwood dowels.',
      'Install 8 soft-close concealed hinges and align cabinet doors.',
      'Sand and apply satin polyurethane finish to lower trim.',
    ],
    requirements: [
      'Finish carpentry portfolio or 3+ years of cabinetry experience.',
      'Own drill, 35mm Forstner bit, and orbital sander.',
    ],
  ),
];

List<SkillSharePosting> createInitialAdminPostings() {
  return [
    SkillSharePosting(
      id: '1',
      title: 'Cross Circuit — Residential Wiring',
      clientName: 'Elena Reyes',
      location: 'Dapitan',
      submittedDate: 'Dec 13, 2026',
      status: 'Pending',
      linkedJob: sampleSkillShareJobs[0],
    ),
    SkillSharePosting(
      id: '2',
      title: 'Kitchen Sink Leak & P-Trap',
      clientName: 'Carmen Bautista',
      location: 'Cagayan de Oro',
      submittedDate: 'Dec 12, 2026',
      status: 'Pending',
      linkedJob: sampleSkillShareJobs[2],
    ),
    SkillSharePosting(
      id: '3',
      title: 'Roof Gutter Waterproofing',
      clientName: 'Dante Navarro',
      location: 'Iligan City',
      submittedDate: 'Dec 12, 2026',
      status: 'Pending',
    ),
    SkillSharePosting(
      id: '4',
      title: 'Site Construction Supervisor',
      clientName: 'Marco Villanueva',
      location: 'Cagayan de Oro',
      submittedDate: 'Dec 11, 2026',
      status: 'Approved',
      linkedJob: sampleSkillShareJobs[1],
    ),
    SkillSharePosting(
      id: '5',
      title: 'Custom Cabinet Hinge Restoration',
      clientName: 'Rafael Mendoza',
      location: 'Dapitan',
      submittedDate: 'Dec 10, 2026',
      status: 'Approved',
      linkedJob: sampleSkillShareJobs[3],
    ),
  ];
}
