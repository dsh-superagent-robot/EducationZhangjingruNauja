// Architecture: EventDrivenState
// Layer: Domain

import Foundation

enum EZNSeedData {
    static func eznDefaultRecords(eznNow: Date = Date()) -> [EZNRecord] {
        let eznCalendar = Calendar(identifier: .gregorian)
        func eznDay(_ eznOffset: Int, eznHour: Int = 0, eznMinute: Int = 0) -> Date {
            let eznBase = eznCalendar.date(byAdding: .day, value: eznOffset, to: eznNow) ?? eznNow
            return eznCalendar.date(bySettingHour: eznHour, minute: eznMinute, second: 0, of: eznBase) ?? eznBase
        }
        var eznRecords: [EZNRecord] = []

        // 学员
        eznRecords.append(.init(
            kind: .student, code: "STU-001", title: "Mia", subtitle: "6岁",
            status: "active", number: 6, tags: ["G2"],
            metadata: ["avatar": "M", "color": "blue", "birthday": "2020-04-18", "level": "G2"]
        ))
        eznRecords.append(.init(
            kind: .student, code: "STU-002", title: "Leo", subtitle: "4岁",
            status: "active", number: 4, tags: ["G1"],
            metadata: ["avatar": "L", "color": "orange", "birthday": "2022-01-09", "level": "G1"]
        ))

        // 课程 / 单元 / 课次
        eznRecords.append(.init(
            kind: .course, code: "CRS-201", title: "探索英语 G2", subtitle: "系统课 · Emma 老师",
            detail: "以真实语境和任务型活动培养孩子的英语理解与表达能力，覆盖自然拼读、核心词汇和日常对话。",
            status: "active", number: 2, tags: ["系统课", "G2"],
            metadata: ["level": "G2", "teacher": "Emma", "units": "UNIT-01,UNIT-02", "color": "navy"]
        ))
        for eznUnitIndex in 1...2 {
            let eznUnitCode = String(format: "UNIT-%02d", eznUnitIndex)
            eznRecords.append(.init(
                kind: .unit, code: eznUnitCode,
                title: eznUnitIndex == 1 ? "Unit 1 · My World" : "Unit 2 · Animal Friends",
                subtitle: "Unit \(eznUnitIndex)",
                detail: eznUnitIndex == 1
                    ? "认识家庭成员、教室物品与日常问候，能用完整句子介绍自己。"
                    : "认识常见动物与栖息地，能描述动物特征并表达喜好。",
                status: "active", number: Double(eznUnitIndex), tags: ["单元介绍", "单元预览"],
                metadata: ["courseCode": "CRS-201", "order": "\(eznUnitIndex)", "lessons": eznUnitIndex == 1 ? "LES-01,LES-02,LES-03" : "LES-04,LES-05,LES-06"]
            ))
        }
        let eznLessonTitles = ["Hello, World!", "My Family", "In the Classroom", "At the Zoo", "Animal Homes", "My Favourite Animal"]
        for eznIndex in 0..<6 {
            let eznCode = String(format: "LES-%02d", eznIndex + 1)
            let eznClassroomCode = String(format: "CLS-%03d", eznIndex + 1)
            let eznPast = eznIndex < 2
            eznRecords.append(.init(
                kind: .lesson, code: eznCode, title: eznLessonTitles[eznIndex],
                subtitle: "Lesson \(eznIndex + 1)",
                detail: "本课围绕\(eznLessonTitles[eznIndex])展开，通过歌曲、闪卡和角色扮演完成核心句型练习。",
                status: eznPast ? "finished" : "upcoming",
                number: Double(eznIndex + 1), tags: eznIndex == 3 ? ["核心词", "语法"] : ["核心词"],
                metadata: [
                    "courseCode": "CRS-201",
                    "unitCode": eznIndex < 3 ? "UNIT-01" : "UNIT-02",
                    "order": "\(eznIndex + 1)",
                    "classroomCode": eznClassroomCode,
                    "words": eznIndex < 3 ? "hello,family,mother,father,classroom,book" : "zoo,panda,tiger,habitat,forest,ocean",
                    "grammar": eznIndex < 3 ? "This is my ... / I am ..." : "It lives in ... / I like ..."
                ]
            ))
            let eznStart = eznPast ? eznDay(-7 + eznIndex, eznHour: 19, eznMinute: 0) : eznDay(eznIndex - 1, eznHour: eznIndex == 2 ? 19 : 18, eznMinute: 30)
            eznRecords.append(.init(
                kind: .classroom, code: eznClassroomCode, title: eznLessonTitles[eznIndex],
                subtitle: "Unit \(eznIndex < 3 ? 1 : 2) · Lesson \(eznIndex + 1)",
                detail: eznPast ? "已完成课堂，可查看课堂回放与学习报告。" : "待上课，请提前 10 分钟进入教室。",
                status: eznPast ? "finished" : "upcoming",
                number: Double(eznIndex + 1),
                date: eznStart, endDate: eznStart.addingTimeInterval(25 * 60),
                tags: eznPast ? ["已上课堂"] : ["待上课堂"],
                metadata: [
                    "courseCode": "CRS-201", "lessonCode": eznCode, "teacher": "Emma",
                    "studentCode": "STU-001", "replay": eznPast ? "available" : "pending",
                    "homeworkCodes": eznIndex == 1 ? "HW-001,HW-002" : (eznIndex == 0 ? "HW-003" : ""),
                    "cover": eznIndex % 2 == 0 ? "book" : "pawprint",
                    "homeworkTitle": eznIndex == 1 ? "Unit 1 家庭主题口语练习" : "课堂朗读与词汇练习"
                ]
            ))
        }

        // 老师
        let eznTeacherData: [(String, String, String, String, String, String, Int, Bool)] = [
            ("TEA-01", "Emma", "英国", "剑桥大学 · 教育学硕士", "英音", "热爱用故事和游戏带孩子自然开口。课堂节奏轻快，注重每个孩子的表达机会。", 8, true),
            ("TEA-02", "Olivia", "美国", "纽约大学 · 语言学学士", "美音", "擅长自然拼读与阅读启蒙，会用丰富的肢体语言帮助孩子理解新词。", 6, false),
            ("TEA-03", "Lucas", "加拿大", "多伦多大学 · 英语文学学士", "美音", "课堂幽默有耐心，善于用问题引导孩子完整表达自己的观点。", 5, true),
            ("TEA-04", "Sophie", "澳大利亚", "悉尼大学 · 对外英语教学硕士", "澳音", "注重口语输出与舞台感，鼓励孩子大胆尝试，在鼓励中建立自信。", 7, false)
        ]
        for eznTeacher in eznTeacherData {
            eznRecords.append(.init(
                kind: .teacher, code: eznTeacher.0, title: eznTeacher.1,
                subtitle: "\(eznTeacher.2) · \(eznTeacher.4)",
                detail: eznTeacher.5, status: "available",
                number: Double(eznTeacher.6), tags: eznTeacher.4 == "英音" ? ["英音"] : ["美音"],
                metadata: [
                    "nationality": eznTeacher.2, "education": eznTeacher.3,
                    "years": "\(eznTeacher.6)", "accent": eznTeacher.4,
                    "avatar": String(eznTeacher.1.prefix(1)), "video": eznTeacher.7 ? "present" : "",
                    "favorite": "false"
                ]
            ))
        }

        // 作业项
        eznRecords.append(.init(
            kind: .homeworkItem, code: "HW-001", title: "口语练习 · My Family",
            subtitle: "Unit 1 · Lesson 2",
            detail: "请录制一段 30 秒左右的视频，用 This is my ... 介绍三位家庭成员。",
            status: "unfinished", number: 0, tags: ["图片", "视频"],
            metadata: [
                "classroomCode": "CLS-002", "teacher": "Emma", "position": "学生用书 P12",
                "requirements": "请拍摄孩子朗读家庭称谓的短视频，画面清晰、声音完整。",
                "feedback": "", "files": "", "type": "video", "maxImages": "6", "maxVideos": "1"
            ]
        ))
        eznRecords.append(.init(
            kind: .homeworkItem, code: "HW-002", title: "课堂练习册 · 家庭树",
            subtitle: "Unit 1 · Lesson 2",
            detail: "完成练习册第 8 页的家庭树，拍照上传即可。",
            status: "unfinished", number: 0, tags: ["图片"],
            metadata: [
                "classroomCode": "CLS-002", "teacher": "Emma", "position": "练习册 P8",
                "requirements": "请上传清晰完整的练习册照片，最多 6 张。",
                "feedback": "", "files": "", "type": "image", "maxImages": "6", "maxVideos": "0"
            ]
        ))
        eznRecords.append(.init(
            kind: .homeworkItem, code: "HW-003", title: "朗读打卡 · Hello",
            subtitle: "Unit 1 · Lesson 1",
            detail: "朗读教材第 4 页对话并上传音频或视频。",
            status: "feedback", number: 0, tags: ["视频"],
            metadata: [
                "classroomCode": "CLS-001", "teacher": "Emma", "position": "学生用书 P4",
                "requirements": "请上传一段朗读视频。",
                "feedback": "发音清晰，Hello 和 Good morning 读得很自然。下次可以再大声一点，让句尾更有力量。",
                "files": "", "type": "video", "maxImages": "0", "maxVideos": "1"
            ]
        ))

        // 学习动态
        eznRecords.append(.init(
            kind: .learningReport, code: "LRN-001", title: "课堂报告 · My Family",
            subtitle: "Emma 老师 · 2026-12-11 19:00", detail: "课堂参与积极，能完整使用 This is my ... 介绍家人。",
            status: "classroom", number: 92, secondaryNumber: 3,
            date: eznDay(-7, eznHour: 19, eznMinute: 0), tags: ["课后报告", "老师反馈", "课堂回放"],
            metadata: ["studentCode": "STU-001", "teacher": "Emma", "correctRate": "0.92", "stars": "3", "duration": "25"]
        ))
        eznRecords.append(.init(
            kind: .learningReport, code: "LRN-002", title: "语音练习 · Hello",
            subtitle: "口语秀 · 2026-12-12 20:15", detail: "示范音频与学员录音已完成对比，发音等级 3 星。",
            status: "practice", number: 86, secondaryNumber: 3,
            date: eznDay(-6, eznHour: 20, eznMinute: 15), tags: ["示范音频", "学员音频", "查看错题"],
            metadata: ["studentCode": "STU-001", "teacher": "Emma", "correctRate": "0.86", "stars": "3", "duration": "12", "question": "Hello! Good morning!"]
        ))
        eznRecords.append(.init(
            kind: .learningReport, code: "LRN-003", title: "作业报告 · 家庭树",
            subtitle: "作业批改 · 2026-12-13 09:30", detail: "AI 批改已完成，建议复习 father / mother 的书写。",
            status: "homework", number: 78, secondaryNumber: 2,
            date: eznDay(-5, eznHour: 9, eznMinute: 30), tags: ["查看详情"],
            metadata: ["studentCode": "STU-001", "correctRate": "0.78", "stars": "2", "duration": "0"]
        ))

        // 课时资产
        eznRecords.append(.init(
            kind: .lessonAccount, code: "ACC-1200", title: "系统课", subtitle: "我的课时",
            status: "active", number: 86, secondaryNumber: 120, tags: ["1200"],
            metadata: ["type": "1200", "purchased": "120", "gifted": "20", "used": "54", "frozen": "0", "booked": "6"]
        ))
        let eznLedgerData: [(String, String, String, Double, Double)] = [
            ("LED-01", "购买课时", "课包购买 · 系统课", 120, -21),
            ("LED-02", "赠送课时", "新客赠课", 20, -21),
            ("LED-03", "课堂消耗", "Unit 1 · Lesson 1", -10, -7),
            ("LED-04", "课堂消耗", "Unit 1 · Lesson 2", -10, -5)
        ]
        for eznLedger in eznLedgerData {
            eznRecords.append(.init(
                kind: .lessonLedger, code: eznLedger.0, title: eznLedger.2,
                subtitle: eznLedger.1, status: eznLedger.3 > 0 ? "in" : "out",
                number: eznLedger.3, date: eznDay(Int(eznLedger.4), eznHour: 10),
                tags: [eznLedger.1]
            ))
        }
        eznRecords.append(.init(
            kind: .makeupLedger, code: "MK-01", title: "购买系统课赠送", subtitle: "补课机会",
            status: "in", number: 2, date: eznDay(-21, eznHour: 10), tags: ["补课机会"]
        ))
        eznRecords.append(.init(
            kind: .makeupLedger, code: "MK-02", title: "使用补课机会", subtitle: "取消课堂",
            status: "out", number: -1, date: eznDay(-3, eznHour: 11), tags: ["补课机会"]
        ))
        eznRecords.append(.init(
            kind: .assessmentLedger, code: "AS-01", title: "购买课包赠送", subtitle: "蓝思测评机会",
            status: "in", number: 2, date: eznDay(-21, eznHour: 10), tags: ["蓝思测评机会"]
        ))
        let eznAssessmentData: [(String, String, String, Int, Int)] = [
            ("ASI-01", "已解锁", "第 1 次测评机会", 1, -9),
            ("ASI-02", "待解锁", "第 2 次测评机会", 0, 120),
            ("ASI-03", "已完成", "第 0 次测评", 3, -60)
        ]
        for eznAssessment in eznAssessmentData {
            eznRecords.append(.init(
                kind: .assessmentInfo, code: eznAssessment.0, title: eznAssessment.1,
                subtitle: eznAssessment.2, status: "\(eznAssessment.3)",
                number: Double(eznAssessment.3),
                date: eznDay(eznAssessment.4, eznHour: 9),
                endDate: eznDay(eznAssessment.4 + 21, eznHour: 9),
                tags: [eznAssessment.1]
            ))
        }

        // 订单
        let eznOrderData: [(String, String, String, Double, String, Int)] = [
            ("ORD-20261201", "96 课时系统课", "系统课 · G2", 3999, "paid", -21),
            ("ORD-20261210", "会员年卡", "单词卡会员 · 年", 3999, "paid", -8),
            ("ORD-20261215", "积分商城兑换", "实体礼品 · 英文绘本", 0, "shipping", -3)
        ]
        for eznOrder in eznOrderData {
            eznRecords.append(.init(
                kind: .order, code: eznOrder.0, title: eznOrder.1, subtitle: eznOrder.2,
                detail: "订单实付金额与学习权益已同步。", status: eznOrder.4,
                number: eznOrder.3, date: eznDay(eznOrder.5, eznHour: 14),
                tags: [eznOrder.1],
                metadata: ["type": eznOrder.1.contains("会员") ? "subscription" : (eznOrder.4 == "shipping" ? "mall" : "course"), "channel": "Apple Pay", "refund": ""]
            ))
        }
        // 课时包
        eznRecords.append(.init(
            kind: .classPackage, code: "PKG-96", title: "96 课时系统课", subtitle: "系统课 · 有效期 365 天",
            detail: "适合稳定学习的孩子，平均每周 2 次课，赠送 20 课时与 2 次蓝思测评机会。",
            status: "onSale", number: 3999, secondaryNumber: 96, tags: ["热销"],
            metadata: ["lessons": "96", "bonus": "20", "period": "365", "saleType": "1", "currency": "USD"]
        ))
        eznRecords.append(.init(
            kind: .classPackage, code: "PKG-24", title: "24 课时体验包", subtitle: "系统课 · 有效期 180 天",
            detail: "轻量体验包，适合初次了解课程体系的家庭。",
            status: "onSale", number: 1299, secondaryNumber: 24, tags: ["入门"],
            metadata: ["lessons": "24", "bonus": "0", "period": "180", "saleType": "1", "currency": "USD"]
        ))

        // 积分
        let eznPointProducts: [(String, String, String, Int, Int, String, String)] = [
            ("PT-01", "英文原版绘本套装", "实体礼品", 1200, 0, "books.vertical.fill", "精选 5 册英文原版绘本，适合 4-8 岁亲子共读。"),
            ("PT-02", "小学员定制水杯", "实体礼品", 800, 0, "cup.and.saucer", "食品级不锈钢保温杯，附孩子姓名定制服务。"),
            ("PT-03", "1 对 1 口语体验课", "课程权益", 2000, 0, "mic", "25 分钟真人外教口语体验课，可指定老师。"),
            ("PT-04", "会员 7 天体验卡", "课程权益", 600, 0, "crown", "开通 7 天会员，畅享专属绘本、儿歌与课堂回放。")
        ]
        for eznPoint in eznPointProducts {
            eznRecords.append(.init(
                kind: .pointProduct, code: eznPoint.0, title: eznPoint.1, subtitle: eznPoint.2,
                detail: eznPoint.6, status: "onSale", number: Double(eznPoint.3),
                secondaryNumber: Double(eznPoint.4), tags: [eznPoint.2],
                metadata: ["category": eznPoint.2, "icon": eznPoint.5, "cash": "\(eznPoint.4)", "type": eznPoint.2 == "实体礼品" ? "ENTITY" : "RIGHTS"]
            ))
        }
        let eznPointLedgers: [(String, String, String, Double, Int)] = [
            ("PL-00", "初始积分", "BONUS", 1130, -30),
            ("PL-01", "分享活动奖励", "SHARE", 200, -15),
            ("PL-02", "积分兑换", "EXCHANGE", -500, -8),
            ("PL-03", "完成学习任务", "BONUS", 150, -5),
            ("PL-04", "邀请好友注册", "SHARE", 300, -2)
        ]
        for eznPointLedger in eznPointLedgers {
            eznRecords.append(.init(
                kind: .pointLedger, code: eznPointLedger.0, title: eznPointLedger.1,
                subtitle: eznPointLedger.2, status: eznPointLedger.3 > 0 ? "ADD" : "SUBTRACT",
                number: eznPointLedger.3, date: eznDay(eznPointLedger.4, eznHour: 16),
                tags: [eznPointLedger.2]
            ))
        }

        // 优惠券
        let eznCoupons: [(String, String, String, Double, Double, String, Int, Int)] = [
            ("CP-01", "新客专享券", "满 199 减 30", 3000, 19900, "20", -2, 20),
            ("CP-02", "会员续费券", "满 399 减 50", 5000, 39900, "21", 2, 60),
            ("CP-03", "春季课程券", "满 999 减 100", 10000, 99900, "30", -20, -3),
            ("CP-04", "绘本兑换券", "积分商城可用", 1500, 0, "40", -60, -10)
        ]
        for eznCoupon in eznCoupons {
            eznRecords.append(.init(
                kind: .coupon, code: eznCoupon.0, title: eznCoupon.1, subtitle: eznCoupon.2,
                detail: "适用于系统课与会员购买，单笔订单限用一张。", status: eznCoupon.5,
                number: eznCoupon.3, secondaryNumber: eznCoupon.4,
                date: eznDay(eznCoupon.6, eznHour: 0), endDate: eznDay(eznCoupon.7, eznHour: 23, eznMinute: 59),
                tags: ["满减券"]
            ))
        }

        // 任务
        let eznTasks: [(String, String, String, String, Double, Int, Int, String)] = [
            ("TK-01", "本周分享有礼", "周任务", "分享学习海报到朋友圈，保留 24 小时并上传截图。", 100, 1, 1, "unshared"),
            ("TK-02", "邀请好友试听", "邀请推荐", "邀请 1 位好友完成试听，双方各得 300 积分。", 300, 0, 1, "shared"),
            ("TK-03", "完成 3 次课堂", "完课任务", "本月完成 3 次课堂，即可领取会员 7 天体验。", 0, 2, 3, "confirmed")
        ]
        for eznTask in eznTasks {
            eznRecords.append(.init(
                kind: .task, code: eznTask.0, title: eznTask.1, subtitle: eznTask.2,
                detail: eznTask.3, status: eznTask.7 == "confirmed" ? "completed" : "active",
                number: Double(eznTask.5), secondaryNumber: Double(eznTask.6),
                date: eznDay(-7, eznHour: 0), endDate: eznDay(7, eznHour: 23, eznMinute: 59),
                tags: [eznTask.2],
                metadata: ["reward": "\(eznTask.4)", "shareStatus": eznTask.7, "group": eznTask.2]
            ))
        }
        eznRecords.append(.init(
            kind: .referral, code: "REF-01", title: "好友 138****6621", subtitle: "已注册",
            status: "registered", number: 100, date: eznDay(-12, eznHour: 11), tags: ["注册"]
        ))
        eznRecords.append(.init(
            kind: .referral, code: "REF-02", title: "好友 186****3308", subtitle: "已购课",
            status: "purchased", number: 500, date: eznDay(-4, eznHour: 18), tags: ["购课"]
        ))

        // 地址
        eznRecords.append(.init(
            kind: .address, code: "ADDR-01", title: "张静茹", subtitle: "138****6621",
            detail: "北京市 北京市 朝阳区 望京街道 花家地南街 8 号", status: "default",
            tags: ["北京市", "朝阳区"],
            metadata: ["phone": "13800136621", "province": "北京市", "city": "北京市", "district": "朝阳区", "isDefault": "true"]
        ))

        // 内容专区
        let eznBooks: [(String, String, String, String, Int, String)] = [
            ("BK-01", "The Little Seed", "启蒙绘本", "L1", 0, "一颗小种子在春雨里醒来，跟着它一起认识阳光、泥土和朋友。"),
            ("BK-02", "A Day at the Park", "生活绘本", "L1", 0, "公园里的一天，学会 slide、swing、friend 等日常词汇。"),
            ("BK-03", "The Moon Boat", "睡前绘本", "L2", 1, "月亮小船载着小熊去旅行，在安静的夜色里学会说晚安。"),
            ("BK-04", "Ocean Friends", "自然绘本", "L2", 1, "认识海洋动物与它们的家，感受蓝色星球的奇妙。")
        ]
        for eznBook in eznBooks {
            eznRecords.append(.init(
                kind: .contentBook, code: eznBook.0, title: eznBook.1, subtitle: eznBook.2,
                detail: eznBook.5, status: eznBook.4 == 1 ? "vip" : "free",
                number: Double(String(eznBook.3.dropFirst())) ?? 1, tags: [eznBook.3, eznBook.2],
                metadata: ["level": eznBook.3, "vip": "\(eznBook.4)", "pages": eznBook.0 == "BK-01" ? "6" : "5"]
            ))
        }
        let eznSongs: [(String, String, String, Int, String, String)] = [
            ("SN-01", "Twinkle Twinkle Little Star", "经典儿歌", 0, "twinkle", "Twinkle, twinkle, little star,\nHow I wonder what you are!\nUp above the world so high,\nLike a diamond in the sky."),
            ("SN-02", "Mary Had a Little Lamb", "经典儿歌", 0, "mary", "Mary had a little lamb,\nIts fleece was white as snow;\nAnd everywhere that Mary went,\nThe lamb was sure to go."),
            ("SN-03", "Goodnight Moon", "睡前儿歌", 1, "goodnight", "Goodnight moon, goodnight stars,\nGoodnight friends near and far.\nClose your eyes, softly sing,\nDreams will carry little wings.")
        ]
        for eznSong in eznSongs {
            eznRecords.append(.init(
                kind: .contentSong, code: eznSong.0, title: eznSong.1, subtitle: eznSong.2,
                detail: eznSong.5, status: eznSong.3 == 1 ? "vip" : "free",
                number: 36, tags: [eznSong.2],
                metadata: ["vip": "\(eznSong.3)", "audio": eznSong.4, "plays": "\(eznSong.0 == "SN-01" ? 1280 : 860)"]
            ))
        }

        // 抽奖
        eznRecords.append(.init(
            kind: .lotteryRecord, code: "LOT-01", title: "50 积分", subtitle: "2026-12-10 抽中",
            status: "won", date: eznDay(-8, eznHour: 20), tags: ["积分"]
        ))
        eznRecords.append(.init(
            kind: .lotteryRecord, code: "LOT-02", title: "英文绘本", subtitle: "待填写收货地址",
            status: "pendingAddress", date: eznDay(-1, eznHour: 12), tags: ["实物"]
        ))

        // 消息
        eznRecords.append(.init(
            kind: .notification, code: "MSG-01", title: "今晚 18:30 有课",
            subtitle: "Unit 1 · Lesson 2 · Emma 老师", status: "unread",
            date: eznNow, tags: ["上课提醒"]
        ))

        // 试听
        eznRecords.append(.init(
            kind: .trialBooking, code: "TRIAL-SLOT", title: "免费试听课",
            subtitle: "25 分钟 · 1 对 1 外教", status: "available",
            number: 25, tags: ["4-8 岁"]
        ))

        return eznRecords
    }
}
