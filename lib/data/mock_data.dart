import 'package:flutter/material.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/models/skill_tag_data.dart';
import 'package:job_app/models/timeline_step.dart';

List<InternshipModel> internships = [
  InternshipModel(
    id: '1',
    employerId: '1',
    jobTitle: 'Mobile App Developer Intern',
    companyName: 'Google',
    location: 'Remote',
    internshipPeriod: '3–6 months',
    workType: WorkType.onSite,
    companyLogoUrl: 'assets/images/google-logo.jpg',
    // images: ['assets/images/office2.jpg', 'assets/images/office3.jpg'],

    description:
        'Join our mobile team to build and improve Android '
        'and iOS applications. Work with experienced engineers '
        'and make real impact for millions of users.',
    responsibilities: [
      'Develop and maintain Flutter mobile applications',
      'Collaborate with cross-functional teams',
      'Participate in code reviews',
      'Learn and apply best practices',
    ],
    requirements: [
      'Currently enrolled in a university program',
      'Basic knowledge of Flutter or Android/iOS',
      'Good problem-solving skills',
      'Passionate about mobile development',
    ],
    benefits: [],
    companyWebsite: "",
    isActive: true,
    createdAt: DateTime.now(),
  ),
  InternshipModel(
    id: '1',
    employerId: '1',
    jobTitle: 'Flutter Developer Intern',
    companyName: 'Tech Solutions',
    location: 'Yangon, Myanmar',
    internshipPeriod: '3 months',
    workType: WorkType.hybrid,
    companyLogoUrl: 'assets/images/flutter-logo.png',
    images: [],
    benefits: [],
    companyWebsite: "",
    isActive: true,
    description: '',
    responsibilities: [],
    requirements: [],
    createdAt: DateTime.now(),
  ),
  InternshipModel(
    id: '1',
    employerId: '1',
    jobTitle: 'UI/UX Design Intern',
    companyName: 'Creative Studio',
    location: 'Remote',
    internshipPeriod: '3 months',
    workType: WorkType.remote,
    companyLogoUrl: 'assets/images/figma-logo.png',
    images: [],
    benefits: [],
    companyWebsite: "",
    isActive: true,

    description: '',
    responsibilities: [],
    requirements: [],
    createdAt: DateTime.now(),
  ),
];

final List<String> skills = [
  'Flutter',
  'Dart',
  'UI/UX',
  'Git',
  'Python',
  'Firebase',
  'REST API',
  'Figma',
];

List<Course> courses = [
  Course(
    title: 'Flutter for beginners',
    company: 'Google Developers',
    duration: '2.5 hours',
    level: 'Beginner',
    imageUrl: 'assets/images/flutter-course.png',
  ),
  Course(
    title: 'UI/UX Design Fundamental',
    company: 'Coursera',
    duration: '3 hours',
    level: 'Beginner',
    imageUrl: 'assets/images/figma-logo.png',
  ),
];

List<TimelineStep> steps = [
  TimelineStep(
    title: 'Complete profile',
    subtitle: 'Done',
    state: TimelineStepState.done,
  ),
  TimelineStep(
    title: 'Build your resume',
    subtitle: 'Done',
    state: TimelineStepState.done,
  ),
  TimelineStep(
    title: 'Apply for internship',
    subtitle: "You're here",
    state: TimelineStepState.active,
  ),
  TimelineStep(
    title: 'Attend interviews',
    subtitle: 'Upcoming',
    state: TimelineStepState.upcoming,
  ),
  TimelineStep(
    title: 'Get Hired 🎉',
    subtitle: 'Upcoming',
    state: TimelineStepState.upcoming,
  ),
];

final List<SkillTagData> tags = [
  SkillTagData(
    label: 'Flutter',
    textColor: Colors.lightBlue.shade800,
    backgroundColor: Colors.lightBlue.shade100,
  ),
  SkillTagData(
    label: 'Dart',
    textColor: Colors.blue.shade800,
    backgroundColor: Colors.blue.shade100,
  ),
  SkillTagData(
    label: 'UI/UX',
    textColor: Colors.green.shade800,
    backgroundColor: Colors.green.shade100,
  ),
  SkillTagData(
    label: 'Git',
    textColor: Colors.deepOrange.shade800,
    backgroundColor: Colors.deepOrange.shade100,
  ),
  SkillTagData(
    label: 'Python',
    textColor: Colors.pink.shade800,
    backgroundColor: Colors.pink.shade100,
  ),
  SkillTagData(
    label: 'Firebase',
    textColor: Colors.amber.shade800,
    backgroundColor: Colors.amber.shade100,
  ),
  SkillTagData(
    label: 'Figma',
    textColor: Colors.indigo.shade800,
    backgroundColor: Colors.indigo.shade100,
  ),
];
