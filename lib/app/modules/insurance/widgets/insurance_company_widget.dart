import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../theme/app_colors.dart';
import '../model/insurance_model.dart';

class InsuranceCompaniesWidget extends StatefulWidget {
  final bool isDark;

  const InsuranceCompaniesWidget({Key? key, required this.isDark})
      : super(key: key);

  @override
  State<InsuranceCompaniesWidget> createState() =>
      _InsuranceCompaniesWidgetState();
}

class _InsuranceCompaniesWidgetState extends State<InsuranceCompaniesWidget> {
  final List<InsuranceCompany> _insuranceCompanies = [
    InsuranceCompany(
      name: 'LIC',
      fullName: 'Life Insurance Corporation of India',
      description: 'The largest and most trusted...',
      logoAssetPath: 'assets/images/lic_banner.png',
      color: const Color(0xFF64D5FD),
    ),
    InsuranceCompany(
      name: 'Kotak',
      fullName: 'Kotak Mahindra Life Insurance',
      description: 'Reliable term plans...',
      logoAssetPath: 'assets/images/kotak_banner.png',
      color: const Color(0xFF0078D7),
    ),
   
    InsuranceCompany(
      name: 'LIC',
      fullName: 'Life Insurance Corporation of India',
      description: 'The largest and most trusted...',
      logoAssetPath: 'assets/images/lic_banner.png',
      color: const Color(0xFF64D5FD),
    ),
    InsuranceCompany(
      name: 'Kotak',
      fullName: 'Kotak Mahindra Life Insurance',
      description: 'Reliable term plans...',
      logoAssetPath: 'assets/images/kotak_banner.png',
      color: const Color(0xFF0078D7),
    ),
    
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       // const SizedBox(height: 10),
        SizedBox(
          height: 160.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _insuranceCompanies.length,
            itemBuilder: (context, index) {
              return InsuranceCompanyCard(
                company: _insuranceCompanies[index],
                isDark: widget.isDark,
              );
            },
          ),
        ),
      ],
    );
  }
}

class InsuranceCompanyCard extends StatelessWidget {
  final InsuranceCompany company;
  final bool isDark;

  const InsuranceCompanyCard({
    Key? key,
    required this.company,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120.w,
      height: 106.h,
      margin: EdgeInsets.symmetric(horizontal: 5.h,vertical: 10),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Inner white box with logo
          Container(
            height: 60.w,
            width: 100.h,
           // margin: EdgeInsets.symmetric(horizontal: 10.h, vertical: 10.w),
            // decoration: BoxDecoration(
            //   color: Colors.white,
            //   borderRadius: BorderRadius.circular(8),
            // ),
           // padding: const EdgeInsets.all(8),
            child: Image.asset(
              company.logoAssetPath,
             
            fit: BoxFit.contain,
            ),
          ),
          // Company name
          Container(
            width: double.infinity,
            
          padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(
              company.fullName,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: colors.black),
            ),
          ),
          SizedBox(height: 2.h,)
        ],
      ),
    );
  }
}
