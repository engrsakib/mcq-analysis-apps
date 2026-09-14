import 'package:flutter/material.dart';
import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';

import 'package:get/get.dart';

import '../controllers/user_info_controller.dart';
import '../screens/update_profile_screen.dart';
import '../screens/change_password_screen.dart';

class ProfileSheet extends StatelessWidget {
  const ProfileSheet({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    final UserInfoController userInfoController = Get.find<UserInfoController>();

    return Wrap(
      children: [
        Container(
          padding: EdgeInsets.all(DynamicSize.large()),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Edit page button
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    Get.to(UpdateProfileScreen());
                  },
                  icon: Icon(Icons.edit, color: SColor.textSecondary),

                ),
              ),
              Card(
                elevation: 0,
                color: Colors.grey.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(DynamicSize.small()),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: SColor.textPrimary,
                        child: userInfoController.userInfoList.first.image.isNotEmpty
                            ? CircleAvatar(
                          backgroundImage: NetworkImage(userInfoController.userInfoList.first.image),
                        )
                            : CircleAvatar(
                          backgroundColor: SColor.textPrimary,
                          child: Text(
                            userInfoController.userInfoList.first.name.isNotEmpty
                                ? userInfoController.userInfoList.first.name[0]
                                : '?',
                            style: STextTheme.headLine().copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: SColor.primary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: DynamicSize.medium()),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userInfoController.userInfoList.first.name,
                              style: STextTheme.subHeadLine().copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: SColor.textPrimary,
                              ),
                            ),
                            SizedBox(height: DynamicSize.small()),
                            Text(
                              userInfoController.userInfoList.first.email,
                              style: STextTheme.subHeadLine().copyWith(
                                fontSize: 12,
                                color: SColor.textSecondary,
                              ),
                            ),
                            Text(
                              userInfoController.userInfoList.first.phoneNumber,
                              style: STextTheme.subHeadLine().copyWith(
                                fontSize: 12,
                                color: SColor.textSecondary,
                              ),
                            )
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  userInfoController.userInfoList.first.status,
                                  style: STextTheme.subHeadLine().copyWith(fontSize: 12, color: Colors.green),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DynamicSize.medium()),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.lock_outline, color: SColor.primary),
                title: Text(
                  'Change Password',
                  style: STextTheme.subHeadLine().copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: SColor.textPrimary,
                  ),
                ),
                trailing: Icon(Icons.arrow_forward_ios,
                    size: 16, color: SColor.textSecondary),
                onTap: () {
                  Get.back();
                  Get.to(() => const ChangePasswordScreen());
                },
              ),
              // SizedBox(height: DynamicSize.large()),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   crossAxisAlignment: CrossAxisAlignment.center,
              //   children: [
              //     Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text(
              //           'Total Exam Attempted',
              //           style: STextTheme.subHeadLine().copyWith(
              //             fontSize: 14,
              //             color: SColor.textSecondary,
              //           ),
              //         ),
              //         SizedBox(height: DynamicSize.small()),
              //         Text(
              //           '150',
              //           style: STextTheme.headLine().copyWith(
              //             fontSize: 18,
              //             fontWeight: FontWeight.w700,
              //             color: SColor.primary,
              //           ),
              //         ),
              //       ],
              //     ),
              //     SizedBox(
              //       width: DynamicSize.large(),
              //       child: VerticalDivider(color: SColor.borderColor, thickness: 1),
              //     ),
              //     Column(
              //       crossAxisAlignment: CrossAxisAlignment.end,
              //       children: [
              //         Text(
              //           'Total Points',
              //           style: STextTheme.subHeadLine().copyWith(
              //             fontSize: 14,
              //             color: SColor.textSecondary,
              //           ),
              //         ),
              //         SizedBox(height: DynamicSize.small()),
              //         Text(
              //           '1,250',
              //           style: STextTheme.headLine().copyWith(
              //             fontSize: 18,
              //             fontWeight: FontWeight.w700,
              //             color: SColor.primary,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ],
              // )
            ],
          ),
        ),
      ],
    );
  }
}