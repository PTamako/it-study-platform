#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build 10,000 attributed sentence cards offline from a committed source snapshot."""
import argparse, csv, hashlib, io, json, os, re, tarfile, tempfile, time, urllib.error, urllib.request
from datetime import datetime, timezone
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "migrations/0081_language_sentence_cards.sql"
OUT_REFRESH = ROOT / "migrations/0082_refresh_language_sentence_annotations.sql"
OUT_REFRESH_LATEST = ROOT / "migrations/0084_refresh_contextual_bilingual_annotations.sql"
OUT_REBUILD = ROOT / "migrations/0087_rebuild_contextual_bilingual_sentence_cards.sql"
OUT_PRECISION_REFRESH = ROOT / "migrations/0115_refresh_precise_bilingual_annotations.sql"
CACHE = Path("/tmp/language-sentence-sources")
CACHE.mkdir(exist_ok=True)
SENTENCES_URL = "https://downloads.tatoeba.org/exports/sentences.tar.bz2"
LINKS_URL = "https://downloads.tatoeba.org/exports/links.tar.bz2"

def download(url, path):
    # Retry transient public-export connection resets, while keeping partial bytes
    # outside the trusted cache. Never reuse a failed download as a valid archive.
    if path.exists() and path.stat().st_size:
        return path
    path.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "it-study-platform-language-seed/1.0"})
    for attempt in range(3):
        temp_path = None
        try:
            with tempfile.NamedTemporaryFile(mode="wb", dir=str(path.parent), prefix=path.name + ".", suffix=".part", delete=False) as out:
                temp_path = Path(out.name)
                with urllib.request.urlopen(req, timeout=300) as response:
                    expected_length = response.headers.get("Content-Length")
                    received = 0
                    while True:
                        chunk = response.read(1024 * 1024)
                        if not chunk:
                            break
                        out.write(chunk)
                        received += len(chunk)
                    if expected_length is not None and received != int(expected_length):
                        raise IOError("Incomplete Tatoeba download: expected {} bytes, got {}".format(expected_length, received))
                    if not received:
                        raise IOError("Empty Tatoeba download")
            os.replace(str(temp_path), str(path))
            return path
        except (OSError, EOFError, urllib.error.URLError) as error:
            if attempt == 2:
                raise
            print("Temporary Tatoeba download failure (attempt {}/3): {}. Retrying.".format(attempt + 1, error), flush=True)
            time.sleep(2 ** attempt)
        finally:
            if temp_path is not None and temp_path.exists():
                temp_path.unlink()
    raise RuntimeError("Failed Tatoeba download: " + url)

def norm(value):
    return re.sub(r"\s+", " ", str(value or "")).strip()

def sql(value):
    return "'" + str(value or "").replace("\x00", "").replace("'", "''") + "'"

def rows_in_tar(path, suffix, source_url):
    # Old caches might have been populated by a download interrupted mid-stream.
    # tarfile.getmembers() decompresses the archive and exposes broken bzip2 EOF.
    # Re-download only this public archive once; never touch D1 or user progress.
    for attempt in range(2):
        archive = None
        try:
            archive = tarfile.open(path, "r:bz2")
            member = next((item for item in archive.getmembers() if item.name.endswith(suffix)), None)
            if member is None:
                raise tarfile.ReadError("Tatoeba export is missing " + suffix)
            raw = archive.extractfile(member)
            if raw is None:
                raise tarfile.ReadError("Could not read Tatoeba export " + suffix)
            return archive, csv.reader(io.TextIOWrapper(raw, encoding="utf-8", newline=""), delimiter="\t")
        except (EOFError, OSError, tarfile.TarError) as error:
            if archive is not None:
                archive.close()
            if attempt:
                raise RuntimeError("Tatoeba export is still incomplete after a fresh download: " + str(path)) from error
            print("Invalid or incomplete Tatoeba cache; downloading a fresh copy:", path, flush=True)
            if path.exists():
                path.unlink()
            download(source_url, path)
    raise RuntimeError("Could not open Tatoeba export: " + str(path))

JP_WORK = re.compile(r"会社|仕事|職場|会議|打ち合わせ|報告|資料|確認|連絡|お客様|メール|電話|納期|依頼|申請|提出|対応|営業|面接|プロジェクト|システム|契約|請求|休暇|残業|出勤|退勤|上司|同僚|担当|共有|相談|予定|予約|変更|説明|承認|見積|部署|勤務")
EN_WORK = re.compile(r"\b(company|work|office|meeting|report|document|confirm|contact|client|customer|email|phone|deadline|request|application|submit|support|sales|interview|project|system|contract|invoice|leave|overtime|manager|colleague|team|share|discuss|schedule|appointment|explain|approve|estimate|department|presentation|coworker)\b", re.I)
JP_VOCAB = [
 ("代わりに","代替／代劳","「代わりに」は固定搭配，表示代替或代为完成；不能把结尾「に」单独释作目的地。"),
 ("これ","这个／这","指向当前语境中可识别的事物；「これ誰の傘ですか」中的「これ」指眼前的伞"), ("それ","那个／那","指向听话人附近或前文提到的事物"), ("あれ","那个（较远处）","指说话人与听话人都相对较远的事物"), ("誰","谁","疑问代词，用于询问人物；「誰の＋名词」询问所属者"),
 ("旅行","旅行、旅游","表示外出旅行；在「旅行が楽しみです」中，是令人期待的事情"),
 ("よろしくお願いします","麻烦你了／请多关照","用于请求、协作或初次见面后的礼貌表达"),
 ("ありがとうございます","非常感谢","礼貌感谢"), ("すみません","不好意思／对不起","可用于道歉、搭话或轻度致谢"),
 ("お願いします","拜托了／请","礼貌提出请求"), ("確認","确认","职场常见词，可说「確認します」"),
 ("連絡","联系","常见表达「ご連絡します」"), ("相談","商量／咨询","「相談する」表示与他人商量"),
 ("資料","资料","工作中常指文件或会议材料"), ("会議","会议","常见搭配「会議に参加する」"),
 ("予定","安排／计划","常见搭配「予定があります」"), ("大丈夫","没关系／没问题","根据语境表达许可或状态良好"),
 ("必要","必要","常见句型「〜が必要です」"), ("可能","可能","常见句型「〜が可能です」"),
 ("変更","变更","常见搭配「予定を変更する」"), ("対応","处理／应对","职场常用「対応します」"),
 ("明日","明天","时间表达"), ("今日","今天","时间表达"), ("時間","时间","常见搭配「時間があります」"),
 ("仕事","工作","可指工作内容或职业"), ("会社","公司","职场与商务常用词"), ("ください","请","接在动词て形后构成礼貌请求"),
 ("思います","我认为","表达个人判断或意见"), ("できます","能／可以","表示能力或可行性"),
 ("行きます","去","礼貌体动词"), ("します","做","する的礼貌体"),

 ("私","我","第一人称代词；具体指代依语境判断"), ("人","人","指人或人物"), ("友達","朋友","表示朋友关系"), ("家族","家人／家庭","指家庭成员"), ("家","家","可指住宅或家庭"),
 ("学校","学校","教育场所"), ("日本","日本","国家名称"), ("日本語","日语","语言名称"), ("英語","英语","语言名称"), ("水","水","常见饮品或物质名词"),
 ("食べる","吃","基本动词；ます形为「食べます」"), ("食べます","吃","「食べる」的礼貌体"), ("飲む","喝","基本动词；ます形为「飲みます」"), ("飲みます","喝","「飲む」的礼貌体"),
 ("見る","看","表示观看或查看"), ("見ます","看","「見る」的礼貌体"), ("聞く","听／询问","依语境表示听取或提问"), ("話す","说／交谈","表示说话或交流"), ("読む","读","表示阅读"), ("書く","写","表示书写"),
 ("買う","买","表示购买"), ("来る","来","表示来到说话人所在处或指定地点"), ("帰る","回去／回家","表示返回"), ("寝る","睡觉","表示睡眠"), ("起きる","起床／醒来","表示从睡眠中醒来"),
 ("好き","喜欢","常用「N が好きです」表达喜好"), ("嫌い","不喜欢","常用「N が嫌いです」表达不喜欢"), ("面白い","有趣","い形容词"), ("楽しい","开心／愉快","描述体验或心情"), ("忙しい","忙","い形容词"),
 ("暑い","热","通常描述天气或环境温度"), ("寒い","冷","通常描述天气或环境温度"), ("新しい","新","い形容词"), ("古い","旧","い形容词"), ("高い","高／贵","依语境表示高度或价格"), ("安い","便宜","描述价格低"), ("早い","早","描述时间较早"), ("遅い","晚／慢","依语境表示时间晚或速度慢"),
 ("きれい","漂亮／干净","な形容词；修饰名词时用「きれいな」"), ("静か","安静","な形容词"), ("元気","精神好／有活力","常见表达「元気です」"), ("おいしい","好吃","描述食物味道"), ("問題","问题","可指疑问、困难或待解决事项"), ("方法","方法","表示做事的方式"), ("理由","理由","说明原因"), ("経験","经验／经历","可指过去经历或积累的经验"),
 ("気持ち","心情／感受","表达内心感受"), ("場所","地点／地方","指位置或场所"), ("電車","电车","日本日常交通方式"), ("駅","车站","常见交通场景词"), ("店","店铺","指商店或店家"), ("病院","医院","医疗场所"), ("お金","钱","金钱"), ("名前","名字","姓名或称呼"), ("天気","天气","天气状况"), ("雨","雨","天气相关名词"), ("週末","周末","星期六、日附近的休息时段"),
 ("何","什么","疑问代词"), ("どこ","哪里","询问地点"), ("いつ","什么时候","询问时间"), ("誰","谁","询问人物"), ("なぜ","为什么","询问原因"), ("どう","怎样／如何","询问方式或状态"), ("いつも","总是／平时","频率副词"), ("よく","经常／很好","依语境表示频率或程度"), ("とても","非常","程度副词"), ("少し","一点儿","表示少量或轻微程度"), ("たくさん","很多","表示数量多"), ("一緒","一起","常见表达「一緒に」"), ("大切","重要／珍贵","な形容词"), ("予約","预约","可用于餐厅、医院、会议等场景"), ("電話","电话","可指电话设备或通话"), ("週","周","时间单位"), ("今日","今天","指当天"), ("明日","明天","指第二天"), ("昨日","昨天","指前一天"),
 ("こと","事情／……这件事","形式名词，常把前面的动词或句子名词化；具体含义依上下文判断"),
 ("もの","东西／事物","可指具体物品，也可用于抽象表达，需结合上下文理解"),
 ("ところ","地方／时候／阶段","可指地点、时间点或动作所处阶段"),
 ("ため","为了／因为","常见于目的或原因表达，需结合前后结构判断"),
 ("場合","情况／场合","用于说明某种条件或情形"),
 ("一度","一次／一度","表示次数，也可用于「一度確認する」等表达"),
 ("最近","最近","指近期发生或持续的事情"),
 ("例えば","例如","用于引出例子"),
 ("しかし","但是","用于引出转折"),
 ("そして","然后／而且","连接前后内容"),
 ("また","又／另外","可表示重复或补充信息"),
 ("つまり","也就是说","用于总结或换一种方式说明"),
 ("実際","实际上","用于说明实际情况"),
 ("特に","尤其","强调某项内容"),
 ("最初","最初／一开始","表示开始阶段"),
 ("最後","最后","表示最终阶段或最后一项"),
 ("結果","结果","表示某个过程产生的结果"),
 ("情報","信息","表示可传递或处理的资料"),
 ("内容","内容","指事项或资料所包含的信息"),
 ("利用","使用／利用","常见于服务、系统或资源的使用"),
 ("管理","管理","表示维护、控制或组织资源"),
 ("開発","开发","常用于软件和系统开发"),
 ("設定","设置／配置","指为系统或功能指定参数"),
 ("機能","功能","指系统或产品提供的能力"),
 ("処理","处理","表示执行操作或处理数据"),
 ("作業","工作／作业","指需要完成的具体任务"),
 ("問題","问题","可指疑问、困难或待解决事项"),
 ("状況","情况／状态","说明当前环境或进展"),
 ("理由","理由","解释事情发生的原因"),
 ("説明","说明","将内容或理由讲清楚"),
 ("紹介","介绍","向他人说明人、事物或服务"),
 ("準備","准备","为后续行动提前安排"),
 ("必要","必要","表示某事不可缺少"),
 ("便利","方便","描述使用或操作上的便利性"),
 ("簡単","简单","描述难度较低"),
 ("難しい","困难","描述难度较高"),
 ("正しい","正确","表示符合事实或规则"),
 ("違う","不同／不对","表示差异或错误"),
 ("同じ","相同","表示一致"),
 ("使う","使用","表示使用工具、方法或资源"),
 ("作る","制作／创建","表示产生或构建某物"),
 ("考える","考虑／思考","表示思考、判断或计划"),
 ("決める","决定","表示作出选择"),
 ("始める","开始","表示着手某项活动"),
 ("終わる","结束","表示某事完成"),
 ("続ける","继续","表示让动作或状态持续"),
 ("変える","改变","表示主动改变某项内容"),
 ("増える","增加","表示数量或程度上升"),
 ("減る","减少","表示数量或程度下降"),
 ("送る","发送／送","表示发送信息或递送物品"),
 ("受け取る","接收／收到","表示接收物品或信息"),
 ("待つ","等待","表示等待某人或某事"),
 ("使えます","可以使用","表示具备使用条件或能力"),
 ("分かります","明白／了解","表示理解或掌握信息"),
 ("教える","告诉／教","表示传授知识或提供信息"),
 ("答える","回答","表示回应问题"),
 ("選ぶ","选择","表示从多个选项中作出选择"),
 ("比べる","比较","表示查看不同事物的差异"),
 ("気をつける","注意／小心","用于提醒留意风险或细节"),
 ("もう","已经／再","可表示某事已发生，也可表示追加或再次，需结合上下文判断"),
 ("まだ","还／尚未","表示状态持续或某事尚未发生"),
 ("すぐ","马上／立刻","表示时间上很快或距离很近"),
 ("もちろん","当然","表示说话人认为某事理所当然"),
 ("本当","真的／事实","用于确认真实性，也常见于「本当に」"),
 ("一番","最／第一","可表示顺序第一，也可用于最高程度"),
 ("たぶん","大概／可能","表示说话人对判断有一定把握但不完全确定"),
 ("ぜひ","务必／一定","用于积极推荐或强烈希望对方尝试某事"),
 ("こちら","这边／这位","礼貌地指向说话人一方或当前一侧"),
 ("そちら","那边／您那边","礼貌地指向听话人一方或对方所在处"),
 ("どちら","哪边／哪一位","「どこ」的礼貌表达，也可询问二者中的哪一个"),
 ("何か","什么／某些东西","用于不特定事物或提出帮助时的询问"),
 ("何も","什么也……","常与否定形式搭配，表示没有任何事物"),
 ("いろいろ","各种各样","表示种类或内容多样"),
 ("みんな","大家／所有人","口语中指群体中的所有人"),
 ("毎日","每天","表示每日反复发生的时间频率"),
 ("自分","自己","指说话人或语境中的相关人物本人"),
 ("一緒に","一起","表示与他人共同进行某项动作"),
]
# Inflect a curated set of common English verbs so surface forms link to lemmas.
EN_VERB_LEMMAS = {
    "try", "go", "come", "get", "give", "use", "find", "tell", "ask", "work",
    "live", "like", "love", "feel", "look", "see", "hear", "speak", "read",
    "write", "eat", "drink", "buy", "help", "start", "finish", "learn", "study",
    "understand", "remember", "forget", "wait", "make", "take", "want", "need",
    "know", "think", "confirm", "discuss", "prepare", "send", "meet", "change",
    "explain", "approve", "share", "support", "submit", "request", "schedule",
}
def english_surface_forms(lemma):
    if lemma not in EN_VERB_LEMMAS or not re.fullmatch(r"[A-Za-z]+", lemma):
        return {}
    lower = lemma.lower()
    irregular = {
        "go": {"went", "gone"}, "come": {"came"},
        "get": {"got", "gotten"}, "give": {"gave", "given"},
        "find": {"found"}, "tell": {"told"}, "speak": {"spoke", "spoken"},
        "read": set(), "write": {"wrote", "written"}, "eat": {"ate", "eaten"},
        "drink": {"drank", "drunk"}, "buy": {"bought"}, "make": {"made"},
        "take": {"took", "taken"}, "think": {"thought"}, "understand": {"understood"},
        "know": {"knew", "known"}, "see": {"saw", "seen"}, "hear": {"heard"},
        "forget": {"forgot", "forgotten"}, "feel": {"felt"}, "send": {"sent"},
        "meet": {"met"}, "teach": {"taught"}, "have": {"had"}, "leave": {"left"},
        "keep": {"kept"}, "hold": {"held"}, "bring": {"brought"}, "run": {"ran"},
        "sit": {"sat"}, "stand": {"stood"}, "pay": {"paid"}, "win": {"won"},
        "lose": {"lost"}, "choose": {"chose", "chosen"}, "drive": {"drove", "driven"},
        "break": {"broke", "broken"}, "begin": {"began", "begun"},
    }
    forms = {lower}
    if lower in irregular:
        forms.update(irregular[lower])
        forms.add(lower[:-1] + "ing" if lower.endswith("e") else lower + "ing")
        if lower.endswith(("s", "sh", "ch", "x", "z", "o")):
            forms.add(lower + "es")
        else:
            forms.add(lower + "s")
        return {form: lemma for form in forms}
    if lower.endswith("y") and len(lower) > 1 and lower[-2] not in "aeiou":
        forms.update({lower[:-1] + "ies", lower[:-1] + "ied", lower + "ing"})
    elif lower.endswith("e"):
        forms.update({lower + "s", lower + "d", lower[:-1] + "ing"})
        if lower.endswith(("s", "sh", "ch", "x", "z", "o")):
            forms.add(lower + "es")
    else:
        forms.update({lower + "s", lower + "ed", lower + "ing"})
        if lower.endswith(("s", "sh", "ch", "x", "z", "o")):
            forms.add(lower + "es")
        if len(lower) >= 3 and lower[-1] not in "aeiouwxy" and lower[-2] in "aeiou" and lower[-3] not in "aeiou":
            forms.update({lower + lower[-1] + "ed", lower + lower[-1] + "ing"})
    return {form: lemma for form in forms}

EN_VOCAB = [
 ("a bit","稍微／有点","表示程度，修饰 early、late 等形容词或副词，不是普通冠词名词短语。"),
 ("customer service representative","客服代表","完整名词短语，指客服人员，不应只突出 a customer。"),
 ("this","这个／这","指向当前语境中可识别的人或物；作代词时可独立指代事物"), ("that","那个／那","指向语境中可识别的人或物；作代词时可独立指代事物"), ("umbrella","伞","遮雨或遮阳的工具，常见表达「an umbrella」"),
 ("could you","能否请你","礼貌请求，比 can you 更委婉"), ("would you","你愿意／能否","常用于礼貌请求"),
 ("thank you","谢谢","常见感谢表达"), ("please","请","礼貌请求标记"), ("confirm","确认","常见搭配 confirm the details"),
 ("schedule","日程／安排","名词或动词，常用于工作安排"), ("meeting","会议","常见搭配 attend a meeting"),
 ("report","报告／汇报","可作名词或动词"), ("document","文件／资料","职场常见名词"),
 ("available","有空的／可用的","询问时间时常用"), ("deadline","截止期限","职场项目管理常用词"),
 ("request","请求／申请","可作名词或动词"), ("update","更新／最新情况","常见搭配 send an update"),
 ("discuss","讨论","常见搭配 discuss the plan"), ("prepare","准备","常见搭配 prepare a report"),
 ("follow up","跟进","职场常用短语动词"), ("let me know","请告诉我","礼貌请求对方提供信息"),
 ("I think","我认为","表达观点"), ("I would like to","我想／我希望","较礼貌的意愿表达"),
 ("have to","必须","表示义务或必要性"), ("need to","需要","表示需要做某事"), ("should","应该","表示建议或义务"),
 ("can","能／可以","表示能力、许可或可能性"), ("will","将会","常用于未来安排或承诺"),
 ("because","因为","引导原因"), ("although","虽然","引导让步关系"), ("if","如果","引导条件"),
 ("when","当……时","引导时间从句"), ("before","在……之前","表示时间先后"), ("after","在……之后","表示时间先后"),

 ("want","想要","表达愿望；常见结构 want to + 动词"), ("need","需要","表达需要；常见结构 need to + 动词"), ("know","知道","表示掌握信息或认识"), ("think","认为／思考","可用于表达观点"), ("make","制作／使得","含义依宾语和结构变化"), ("take","拿／乘坐／花费","多义动词，需结合搭配"), ("go","去","表示移动或前往"), ("come","来","表示向说话人或指定地点移动"), ("get","得到／变得","多义动词，需结合语境"), ("give","给","表示给予"), ("use","使用","表示使用工具或方法"), ("find","找到／发现","表示发现或寻找结果"), ("tell","告诉","常见结构 tell someone something"), ("ask","询问／请求","表示提问或提出请求"), ("work","工作／起作用","可作名词或动词"), ("live","居住／生活","表示居住或生活状态"), ("like","喜欢","表达喜好"), ("love","爱／非常喜欢","表达强烈喜爱"), ("feel","感觉","描述感受或状态"), ("look","看／看起来","依语境表示动作或外观"), ("see","看见／见面","表示视觉或会面"), ("hear","听见","表示听觉接收"), ("speak","说／讲","常用于语言能力或正式发言"), ("read","阅读","表示读文字"), ("write","写","表示书写"), ("eat","吃","表示进食"), ("drink","喝","表示饮用"), ("buy","买","表示购买"), ("help","帮助","可作名词或动词"), ("start","开始","表示启动或着手"), ("finish","完成","表示结束一项任务"), ("try","尝试","表示试着做某事"), ("learn","学习／学会","表示学习过程或结果"), ("study","学习／研究","常指系统学习"), ("understand","理解","表示理解信息"), ("remember","记得","表示记忆或记住"), ("forget","忘记","表示未能记住"), ("wait","等待","常见搭配 wait for"), ("leave","离开／留下","依语境判断"), ("arrive","到达","表示抵达地点"), ("call","打电话／称呼","依语境判断"), ("send","发送","常用于邮件或文件"), ("receive","收到","表示接收信息或物品"), ("check","检查／确认","常见职场动词"), ("open","打开／开放","依语境作动词或形容词"), ("close","关闭／接近","依语境判断"),
 ("important","重要的","形容词，描述重要性"), ("possible","可能的","形容词，描述可行性"), ("difficult","困难的","形容词，描述难度"), ("easy","容易的","形容词，描述难度低"), ("busy","忙的","描述时间安排紧张"), ("happy","开心的","描述情绪"), ("sorry","抱歉的","用于道歉或表达遗憾"), ("ready","准备好的","常见结构 be ready to + 动词"), ("good","好的","常见形容词，具体含义依语境"), ("better","更好","good 的比较级，也可作副词"), ("best","最好","good 的最高级"),
 ("time","时间","可指时间点、时长或可用时间"), ("day","天／日子","时间单位"), ("week","周","时间单位"), ("month","月","时间单位"), ("year","年","时间单位"), ("today","今天","时间副词／名词"), ("tomorrow","明天","时间副词／名词"), ("yesterday","昨天","时间副词／名词"), ("people","人们","people 通常作复数意义"), ("person","人","单数名词"), ("family","家庭／家人","集合名词"), ("friend","朋友","表示朋友关系"), ("home","家","常作副词或名词"), ("house","房子","指建筑物"), ("school","学校","教育场所"), ("language","语言","交流系统"), ("money","钱","不可数名词"), ("problem","问题","困难或待解决事项"), ("question","问题／提问","可指疑问或提问"), ("answer","答案／回答","可作名词或动词"), ("place","地方","指地点"), ("train","火车／训练","依语境判断"), ("station","车站","交通场所"), ("store","商店","零售场所"), ("hospital","医院","医疗场所"), ("weather","天气","天气状况"), ("plan","计划","可作名词或动词"), ("idea","想法","观点或构思"), ("information","信息","不可数名词"), ("reason","原因","解释为何发生"), ("experience","经验／经历","可指经历或经验"), ("result","结果","事件或过程的结果"), ("change","改变／变化","可作名词或动词"), ("new","新的","形容词"), ("old","旧的／年长的","依语境判断"), ("high","高的","描述高度或程度"), ("low","低的","描述高度或程度"), ("early","早的／早地","可作形容词或副词"), ("late","晚的／迟的","可作形容词或副词"),
 ("process","过程／处理","指一系列步骤，也可作动词表示处理"),
 ("system","系统","由相互关联的部分组成的整体"),
 ("service","服务","为用户或其他系统提供的功能"),
 ("support","支持／支援","可指提供帮助或技术支持"),
 ("team","团队","共同完成目标的一组人员"),
 ("member","成员","属于某个群体或团队的人"),
 ("project","项目","有明确目标和期限的一组工作"),
 ("task","任务","需要完成的具体工作"),
 ("detail","细节","事项中的具体信息"),
 ("purpose","目的","行动或设计希望达到的结果"),
 ("example","例子","用于说明某个概念或情况"),
 ("option","选项","可供选择的方案"),
 ("choice","选择","从多个可能性中作出的决定"),
 ("decision","决定","经过考虑后作出的判断或选择"),
 ("result","结果","行动或过程产生的结果"),
 ("effect","影响／效果","某项行动产生的结果"),
 ("level","水平／级别","表示程度、层次或等级"),
 ("value","值／价值","可表示数值或重要性"),
 ("data","数据","可存储、传输或处理的信息"),
 ("file","文件","保存数据或内容的数字对象"),
 ("message","消息","传递的信息或通知"),
 ("change","变化／修改","可作名词或动词，表示改变"),
 ("review","审查／复核","仔细检查内容或成果"),
 ("improve","改善／提高","使质量、状态或性能变得更好"),
 ("provide","提供","向某人或系统交付所需内容"),
 ("include","包括","表示某项内容属于整体的一部分"),
 ("allow","允许","表示许可或使某事成为可能"),
 ("require","要求／需要","表示必要条件或义务"),
 ("follow","跟随／遵循","可表示跟随步骤或遵守规则"),
 ("during","在……期间","介词，表示某段时间内发生的事情"),
 ("while","当……时／而","可引导时间从句或表示对比"),
 ("since","自从／因为","可表示起点时间或原因"),
 ("until","直到","表示动作或状态持续到某个时间"),
 ("unless","除非","引导否定条件"),
 ("instead","代替／反而","表示替代方案或对比"),
 ("already","已经","表示某事在当前时间之前发生"),
 ("still","仍然","表示状态持续"),
 ("yet","还／尚未","常用于疑问句或否定句，也可表示然而"),
 ("almost","几乎","表示接近某个程度或数量"),
 ("usually","通常","表示一般情况下的频率"),
 ("probably","可能／大概","表示较高但不确定的可能性"),
 ("exactly","确切地／正是","表示准确或完全一致"),
 ("clearly","清楚地","表示表达或理解清晰"),
 ("quickly","迅速地","表示动作速度快"),
 ("carefully","仔细地","表示谨慎地执行动作"),
 ("different","不同的","描述差异"),
 ("similar","相似的","描述具有共同特征"),
 ("available","可用的／有空的","依语境表示资源可用或人员有空"),
 ("specific","具体的／特定的","强调明确对象或细节"),
 ("common","常见的／共同的","表示普遍出现或共享"),
 ("simple","简单的","表示结构或操作不复杂"),
 ("clear","清楚的／明确的","表示容易理解或界限明确"),
 ("correct","正确的","表示符合事实或要求"),
 ("necessary","必要的","表示不可缺少"),
 ("effective","有效的","表示能够实现预期结果"),
 ("successful","成功的","表示达到预期目标")
]
# Contextual phrases take priority over short dictionary items; a phrase such
# as “make a phone call” must not be reduced to “make = manufacture”.
JP_VOCAB += [
    ("よくない", "不好／不合适", "「よい」的否定「よくない」，表示不好或不恰当；不能把「よく」单独教成“经常”。"),
    ("夢を見る", "做梦", "固定搭配，梦中经历；这里的「見る」不是单纯视觉观察。"),
    ("できるだけ", "尽可能／尽量", "固定表达，表示在能力和条件允许范围内尽量做到。"),
    ("あとから", "过会儿／稍后", "表示经过一段时间之后，与单独表示起点的「から」区分。"),
    ("このところ", "最近／这段时间", "固定时间表达，不是表示地点的「ところ」。"),
]
EN_VOCAB += [
    ("take a dump", "大便／上厕所", "口语且较粗俗；整体记忆，不是 take = 拿取。"),
    ("make a phone call", "打电话", "固定搭配，make 在此不表示制造实物。"),
    ("leave a message", "留言", "固定搭配，leave 在此不表示离开。"),
    ("play it by ear", "见机行事", "习语，指根据情况临时决定，不是字面上的耳朵。"),
    ("a lot of", "许多／大量", "数量短语，修饰后面的名词，不是完整名词短语。"),
    ("would you like to", "您想／愿意……吗", "征询对方意愿或发出邀请，不等于单纯要求对方帮忙。"),
    ("would like to", "想要／希望……", "常用于客气地表达意愿，例如 I would like to ...。"),
    ("post office", "邮局", "邮政机构/邮局；这里 post 与 office 是复合名词。"),
    ("close by", "在附近", "固定副词短语，表示附近，并非“关闭”。"),
]
JP_GRAMMAR = [
 (r"ようにお願いします","恳请……／希望……","「……ようにお願いします」是表达请求的整体句型，不应只对「に」作地点或时间释义。"),
 (r"んだ(?=[。！？!?…]*$)|(?<!も)のだ(?=[。！？!?…]*$)","说明／解释语气","「のだ」的口语形式「んだ」用于解释、强调当前情况。"),
 (r"誰の[^、。！？!?\s]+?(?=です|だ|だった|[。！？!?…]|$)|何の[^、。！？!?\s]+?(?=です|だ|だった|[。！？!?…]|$)","疑問词＋の＋名词：所属・内容","「誰の＋名詞」は持ち主を、「何の＋名詞」は種類や内容を尋ねる。「の」は疑問詞と名詞をつなぐ。"),
 (r"ですか(?=[。！？!?…]*$)","ですか：礼貌疑问句","名词或な形容词等后接「ですか」构成礼貌疑问；「か」标记疑问，不是独立的重点词汇。"),
 (r"でしょうか(?=[。！？!?…]*$)","でしょうか：委婉疑问","比直接的「ですか」更委婉，常用于询问或确认。"),
 (r"が楽しみです","N が楽しみです","「が」标记期待的事情；「楽しみです」表示对未来事情的期待，如「旅行が楽しみです」"),
 (r"です$","です：礼貌体判断／说明","用于礼貌地说明身份、性质或状态；需结合前面的名词或形容词理解"),
 (r"ます$","动词ます形","动词的礼貌体形式；词干及具体时态需结合前文判断"),
    (r"なければなりません|なければならない","必须……","表达义务或必要性"),
 (r"てもいいですか|てもいいです","可以……吗／可以……","表示许可；疑问形式用于征求许可"),
 (r"てください","请……","动词て形＋ください，用于礼貌请求"),
 (r"ていただけますか","能否请您……","更礼貌的请求表达"), (r"と思います","我认为……","用于表达个人意见或判断"),
 (r"ので","因为……","较柔和地说明原因"), (r"けれども|けれど|けど","但是／虽然","用于转折，也可缓和语气"),
 (r"ながら","一边……一边……","连接同一主体同时进行的动作"),
 (r"たことがあります","曾经……过","表示过去的经历"), (r"たいです","想要……","表达愿望"),
 (r"ています","正在……／持续……","表示动作进行或状态持续"), (r"ことができます","能够……","表示能力或可能性"),
 (r"かもしれません","也许……","表达不确定的推测"), (r"ようにします","尽量做到……","表示有意识地努力形成习惯"),
 (r"てから","……之后","表示先完成前项再进行后项"), (r"までに","在……之前","表示截止时间"),
 (r"について","关于……","表示谈论的主题"), (r"ために","为了……","表示目的或原因，依上下文判断"),
 (r"んです|(?<!も)のです","说明／强调语气","用于解释背景或强调说明"),
 (r"ないでください","请不要……","动词ない形＋でください，用于礼貌地请求对方不要做某事"),
 (r"なくてもいい(?:です)?","不……也可以","表示某动作不是必须的，允许不做"),
 (r"たほうがいい","最好……","用于提出建议，表示某做法更合适"),
 (r"ことにしました|ことにする","决定……","表示说话人作出的决定或选择"),
 (r"ことになりました|ことになる","决定为……／规定为……","表示经过安排或规则形成的决定"),
 (r"ようになりました|ようになる","变得能够……／开始……","表示能力、习惯或状态发生变化"),
 (r"ようと思います|ようと思う","打算……","动词意向形＋と思う，用于表达打算或意图"),
 (r"てみます|てみる","试着……","て形＋みる，表示尝试某个动作"),
 (r"てしまいました|てしまった|てしまう","……完了／不小心……","表示动作完成，也可能带有遗憾或非预期的语气"),
 (r"ておきます|ておく","事先……／先……","表示为后续行动预先做好某事"),
 (r"てあります","已经……好","表示某动作的结果状态被保留，常见于有意准备的情境"),
 (r"てくれます|てくれる","为我／我方做……","表示他人为说话人或说话人一方做某事"),
 (r"てもらいます|てもらう","请别人为我做……","表示说话人接受他人提供的动作或帮助"),
 (r"てあげます|てあげる","为别人做……","表示说话人或相关人物为他人做某事"),
 (r"たらどうですか","……怎么样","用于向对方提出建议"),
 (r"ばいいですか","……就可以吗","用于询问适当的方法或条件"),
 (r"かどうか","是否……","将一个问题或不确定事项作为句子成分"),
 (r"だけでなく","不仅……","表示后项之外还有其他内容，常与「も」呼应"),
 (r"しかありません|しかない","只能……／只有……","与否定形式搭配，表示范围或选择受限"),
 (r"つもりです|つもりだ","打算……","表示说话人的计划或意图"),
 (r"そうです","看起来……／听说……","可表示样态或传闻，需根据接续形式和上下文区分"),
 (r"らしいです|らしい","似乎……／有……特点","可表达传闻或典型特征，需结合上下文判断"),
 (r"みたいです|みたい","好像……","口语中用于比喻或不确定判断"),
 (r"のが好きです|のが得意です|のが苦手です","动词普通形＋のが……","将动作名词化后说明喜好、擅长或不擅长"),
 (r"に行きます|に行く|に来ます|に来る","动词ます形词干＋に行く／来る","表示前往某地进行某项动作"),
 (r"たり[^。！？!?\n]{0,70}?たり(?:します|する)","たり……たりする","列举代表性动作或状态，不表示穷尽全部情况"),

 (r"(?<=[ぁ-んァ-ヶ一-龯])(?:から|まで|より|だけ|しか|は|が|を|に|で|と|へ|の)","名词／短语＋助词","助词标记主题、对象、地点、方向、所属或范围；具体功能要结合句意判断"),
 (r"(?:私|僕|彼|彼女|これ|それ|あれ|誰|何)は","主题提示：N は","「は」提示谈话主题，后续说明主题相关的信息"),
 (r"(?:です|でした)(?=[。！？!?…]*$)","礼貌体判断／说明","礼貌地说明身份、性质或状态；过去形式「でした」表示过去的判断或状态"),
]
EN_GRAMMAR = [
 (r"\b(?:whose|what|which|who)\s+\w+","疑问词问句","疑问词决定询问的人、所属、事物或选择；结合后续词语判断完整问句含义。"),
 (r"^\s*(?:is|are|am|was|were)\s+\w+(?:\s+\w+){0,3}\?","be 动词一般疑问句","将 be 动词放在主语前构成一般疑问句，询问身份、状态或所属等信息。"),
 (r"^\s*(?:do|does|did)\s+\w+\b[^.!?]*\?","do 助动词疑问句","do/does/did 放在主语前构成一般疑问；后接动词原形，did 表示过去时。"),
 (r"\b(?:a|an|the)\s+(?:[A-Za-z]+\s+){1,3}[A-Za-z]+\b","完整名词短语","冠词与后续修饰语、中心名词共同构成名词短语；例如 a very rich country = 一个非常富有的国家。优先标注完整短语，而不是截断成 a rich。"),
(r"\b(?:a|an|the)\s+\w+","冠词＋名词","a/an 通常引入一个非特定的可数单数对象；the 指向语境中可识别的特定对象。"),
 (r"\bwould you\b","Would you…? 礼貌请求","用 would you + 动词原形提出礼貌请求"),
 (r"\bcould you\b","Could you…? 礼貌请求","用 could you + 动词原形提出礼貌请求"),
 (r"\bwould like to\b","would like to + 动词","较礼貌地表达意愿"),
 (r"\b(?:don't|doesn't|didn't|do not|does not|did not)\s+(?:have|need)\s+to\b","不必／不需要","否定必要性：don't have to / don't need to 表示不必做，不等于 must not 所表达的禁止。"),
 (r"\bhave to\b","have to + 动词","表示外部要求或必要性"),
 (r"\bneed to\b","need to + 动词","表示需要做某事"), (r"\bused to\b","used to + 动词","表示过去常有、现在不再持续的习惯或状态"),
 (r"\bhave been\b|\bhas been\b","现在完成相关结构","have/has been 后可接形容词、名词、现在分词或过去分词"),
 (r"\bwill\b","will + 动词原形","常用于预测、承诺或临时决定"), (r"\bshould\b","should + 动词原形","表达建议或合理预期"),
 (r"\bif\b","if 条件从句","引出条件，主句说明条件成立时的结果"),
 (r"\balthough\b|\beven though\b","让步从句","表示“虽然……但是……”"), (r"\bbecause\b","because 原因从句","说明原因"),
 (r"\bwhen\b","when 时间从句","说明某事发生的时间"), (r"\bbefore\b","before 时间从句","表示某事发生在另一件事之前"),
 (r"\bafter\b","after 时间从句","表示某事发生在另一件事之后"), (r"\bthere is\b|\bthere are\b","There is/are 存在句","说明某处存在某人或某物"),
 (r"\bnot only\b","not only… 递进结构","强调不止一种情况"), (r"\btoo\b","too 的常见用法","可表示“太……”或“也”，需看语境"),

 (r"\b(?:I|you|we|they|he|she|it|this|that|there)\s+(?:am|is|are|was|were|have|has|had|do|does|did|can|could|will|would|should|must|may|might)\b","主语＋助动词／系动词","先识别主语，再看助动词或系动词表达的时态、能力、义务或状态"),
 # Removed overly broad subject+verb span: it swallowed the verb and prevented vocabulary morphology highlights.
 (r"\b(?:a|an|the)\s+[A-Za-z]+\b","冠词＋名词短语","冠词提示名词的泛指或特指；a/an 通常引入单数可数名词，the 指向特定对象"),
]

# Curated Japanese verb classes support dictionary-form explanations for common inflections.
JP_VERB_CLASSES = {
    "食べる": ("ichidan", "吃"), "見る": ("ichidan", "看／查看"),
    "寝る": ("ichidan", "睡觉"), "起きる": ("ichidan", "起床／醒来"),
    "できる": ("ichidan", "能／可以"), "考える": ("ichidan", "思考"),
    "飲む": ("mu", "喝"), "読む": ("mu", "读"), "住む": ("mu", "居住"),
    "休む": ("mu", "休息"), "遊ぶ": ("bu", "玩"), "呼ぶ": ("bu", "呼叫"),
    "死ぬ": ("nu", "死"), "聞く": ("ku", "听／询问"), "書く": ("ku", "写"),
    "行く": ("iku", "去"), "泳ぐ": ("gu", "游泳"), "急ぐ": ("gu", "赶快"),
    "話す": ("su", "说／交谈"), "隠す": ("su", "藏起来／隐藏"),
    "買う": ("u", "买"), "会う": ("u", "见面"), "思う": ("u", "认为"),
    "使う": ("u", "使用"), "言う": ("u", "说"), "待つ": ("tsu", "等待"),
    "持つ": ("tsu", "拿／持有"), "立つ": ("tsu", "站立"),
    "帰る": ("ru", "回去／回家"), "取る": ("ru", "拿取"),
    "作る": ("ru", "制作"), "入る": ("ru", "进入"), "する": ("suru", "做"),
    "来る": ("kuru", "来"),
}
def japanese_surface_forms(lemma):
    info = JP_VERB_CLASSES.get(lemma)
    if not info:
        return {}
    cls, zh = info
    forms = {lemma}
    if cls == "ichidan":
        stem = lemma[:-1]
        forms.update({stem+x for x in ("ます", "ました", "ません", "ませんでした", "ない", "なかった", "て", "た")})
    elif cls == "suru":
        forms.update({"します", "しました", "しません", "しない", "して", "した"})
    elif cls == "kuru":
        forms.update({"来ます", "来ました", "来ません", "来ない", "来て", "来た"})
    else:
        stem, ending = lemma[:-1], lemma[-1]
        rows = {
            "u": ("わ","い","い","った","って","わない","わなかった"),
            "tsu": ("た","ち","ち","った","って","たない","たなかった"),
            "ru": ("ら","り","り","った","って","らない","らなかった"),
            "mu": ("ま","み","み","んだ","んで","まない","まなかった"),
            "bu": ("ば","び","び","んだ","んで","ばない","ばなかった"),
            "nu": ("な","に","に","んだ","んで","なない","ななかった"),
            "ku": ("か","き","き","いた","いて","かない","かなかった"),
            "iku": ("か","き","き","った","って","かない","かなかった"),
            "gu": ("が","ぎ","ぎ","いだ","いで","がない","がなかった"),
            "su": ("さ","し","し","した","して","さない","さなかった"),
        }
        a, i, _i2, past, te, negative, neg_past = rows[cls]
        forms.update({stem+i+"ます", stem+i+"ました", stem+i+"ません", stem+a+"ない",
                      stem+a+"なかった", stem+te, stem+past})
    return {form: (lemma, zh) for form in forms}

def japanese_safe_word_span(sentence, start, end, term, kind="vocabulary"):
    """Conservative protection against short kana matches inside longer words."""
    before = sentence[start - 1] if start else ""
    after = sentence[end:end + 5]
    # いつ is not an independent word within そいつ / こいつ / あいつ / どいつ.
    if term == "いつ" and before in {"そ", "こ", "あ", "ど"}:
        return False
    # Do not treat the stem 分からない as a causal/starting-point から.
    if term == "から" and sentence[:start].endswith(("分", "判", "解", "わ")) and re.match(r"ない|なかった|ず", after):
        return False
    # A mora can look like a particle inside a verb or fixed expression.
    # With no morphological proof, omit a misleading standalone gloss.
    prefix = sentence[:start]
    if term == "に" and (prefix.endswith("代わり") or (prefix.endswith("よう") and after.startswith("お願いします"))):
        return False  # 代わりに／ようにお願いします are cohesive phrases
    if term == "で" and (
        after.startswith(("きる", "きない", "きます", "きました", "きません", "きた", "きて", "きれば"))
        or re.search(r"(?:[0-9０-９一二三四五六七八九十]+(?:歩|日|分|時間|週間|か月|ヶ月|年))$", prefix)
        or re.search(r"(?:る|た|ない)上$", prefix)
        or (prefix.endswith("天気予報") and after.startswith("は"))
    ):
        return False  # できる／もう一歩で／生きる上で／天気予報では
    if term == "と" and prefix.endswith("へ"):
        return False  # へと: directional emphasis, not quotation or companion
    # Frequent fixed expressions and inflections are not detachable particles.
    if term == "だけ" and prefix.endswith("いた") and re.match(r"(?:る|ます|ません|ない|れ|た)", after):
        return False  # いただける／いただけます
    if term == "の" and prefix.endswith(("こ", "そ", "あ", "ど", "ほん", "も")):
        return False  # この／その／あの／どの／ほんの／もの
    if term == "と" and (after.startswith(("ても", "き")) or prefix.endswith(("こ", "あ"))):
        return False  # とても／とき／こと／あと（あ + と）
    if term == "に" and prefix.endswith(("確か", "本当", "非常", "特", "実")):
        return False  # adverbial 確かに／本当に／特に
    if term == "で" and prefix.endswith("いつ") and after.startswith("も"):
        return False  # いつでも
    if term == "あれ" and after.startswith("ば"):
        return False  # あれば = ある conditional
    # Kana-leading entries embedded in an uninterrupted hiragana word are
    # uncertain; prefer a missed highlight to a false explanation.
    if kind == "vocabulary" and term and re.match(r"[ぁ-ん]", term[0]) and re.match(r"[ぁ-ん]", before) and before not in {"は", "が", "を", "に", "で", "と", "へ", "の", "も"}:
        return False
    return True

EN_MODIFIERS = {
    "very", "really", "quite", "rather", "extremely", "incredibly",
    "rich", "large", "small", "new", "old", "good", "great", "nice",
    "beautiful", "different", "important", "difficult", "easy",
    "long", "short", "interesting", "expensive", "cheap", "fast",
    "quick", "busy", "available", "first", "last", "best", "better",
    "excellent", "bad", "modern", "simple", "correct", "clear",
    "strong", "early", "late", "special", "popular", "common",
    "big", "little", "young", "kind", "happy", "final", "main",
    "international", "Japanese", "English", "hard", "appropriate",
}

def english_unsafe_sense(sentence, start, end, term, kind="grammar"):
    """Skip demonstrably misleading annotations; preserve true constructions."""
    before, after = sentence[:start], sentence[end:]
    phrase = term.casefold()
    if phrase in {"would you", "could you"} and before.strip() and not re.search(r"[,!?。.]\s*$", before):
        return True  # embedded hypothetical question, not a direct polite request
    if phrase == "have to" and re.search(r"\bwhat(?:'ll| will) you\s*$", before, re.I) and re.match(r"\s*(?:drink|eat)\b", after, re.I):
        return True  # context may be an offer rather than an obligation
    if phrase == "need to" and re.search(r"\b(?:the|a)\s+$", before, re.I):
        return True  # nominal 'the need to ...', not a verbal construction
    if phrase in {"have to", "need to"} and re.search(r"\b(?:don't|doesn't|didn't|do not|does not|did not)\s+$", before, re.I):
        return True  # negation means no obligation, not necessity
    if phrase == "used" and re.search(r"\b(?:am|is|are|was|were|be|been|being|get|gets|got|getting)(?:n't)?\s+(?:not\s+)?$", before, re.I) and re.match(r"\s+to\b", after, re.I):
        return True  # be used to must not be taught as 'use'
    if phrase == "used to" and re.search(r"\b(?:am|is|are|was|were|be|been|being|get|gets|got|getting)(?:n't)?\s+(?:not\s+)?$", before, re.I):
        return True  # accustomed to, or passive-purpose use
    if re.fullmatch(r"(?:I|you|we|they|he|she|it|this|that|there)\s+(?:have|has|had)", term, re.I) and re.match(r"\s+to\b", after, re.I):
        return True  # Don't let 'I have' conceal the more useful 'have to'
    if re.fullmatch(r"(?:i|you|we|they|he|she|it|this|that|there)\s+(?:have|has|had)", phrase, re.I) and re.match(r"\s+(?:an?|the|my|our|their|your)\s+", after, re.I):
        return True  # lexical have = possess/hold, not the auxiliary in this case
    if re.fullmatch(r"(?:you|we|they|he|she|i)\s+would", phrase, re.I) and re.match(r"\s+like\s+to\b", after, re.I):
        return True  # prefer the whole would like to phrase, not a vague auxiliary span
    if phrase == "like" and re.match(r"\s+(?:a|an|the)\s+\w+", after, re.I) and re.search(r"\b(?:eat|eats|eating|ate|run|runs|ran|looks?|behaves?|acts?)\s+$", before, re.I):
        return True  # 'eat like a pig': comparison preposition, not liking
    if phrase in {"abandoned", "advanced"} and re.search(r"\b(?:i|you|he|she|we|they|tom|mary)\s+$", before, re.I) and re.match(r"\s+(?:them|him|her|us|me|to|the|an?|their)\b", after, re.I):
        return True  # ECDICT adjective headword used as a past-tense verb
    if kind == "grammar" and re.match(r"^a bit\s+(?:early|late|more|less|better|worse|faster|slower|longer|shorter)\b", phrase, re.I):
        return True  # an adverbial degree phrase is not an article+noun phrase
    if kind == "vocabulary" and phrase == "a bit" and re.match(r"\s+of\b", after, re.I):
        return True  # a bit of is a partitive construction, not an adverb
    if kind == "grammar" and phrase == "a bit" and re.match(r"\s+(?:early|late|more|less|better|worse|faster|slower|longer|shorter)\b", after, re.I):
        return True  # avoid the shorter misleading article+noun grammar highlight
    if phrase == "meeting" and re.search(r"\b(?:my|your|his|her|our|their)\s+$", before, re.I) and re.match(r"\s+(?:him|her|them|me|us|you)\b", after, re.I):
        return True  # 'my meeting him' is a gerund, not a conference
    if phrase == "that" and (re.search(r"\b(?:said|say|says|knew|know|think|thought|sorry|glad|certain|aware)\s+$", before, re.I) or
                            (re.search(r"\b(?:water|information|work|data|rules)\s+$", before, re.I) and re.match(r"\s+(?:is|was|fell|will|has|had)\b", after, re.I))):
        return True  # complementizer/relative pronoun, not demonstrative 'that'
    if phrase in {"a lot", "a lot of"} and re.match(r"\s+of\b", after, re.I):
        return phrase == "a lot"  # quantity phrase is the proper whole span
    if phrase == "close" and re.match(r"\s+by\b", after, re.I):
        return True  # 'close by' means nearby, not shutting a door
    if phrase == "leave" and re.match(r"\s+(?:him|her|me|us|them|you)\s+a\s+message\b", after, re.I):
        return True  # teach the whole "leave someone a message" phrase
    if phrase in {"take", "make", "leave"} and re.match({
        "take": r"\s+a\s+dump\b", "make": r"\s+a\s+phone\s+call\b",
        "leave": r"\s+a\s+message\b",
    }[phrase], after, re.I):
        return True  # annotate the idiom as one indivisible vocabulary unit
    if re.match(r"who(?:\s+|$)", phrase) and before.strip() and not re.search(r"[.?!]\s*$", before):
        return True  # relative clause 'people who are ...' is not a wh-question
    return False

def safe_english_article_phrase(text):
    """Only keep an article's modifier chain through a plausible head noun.

    The previous open-ended regex swallowed predicates: 'the plan is ready'
    became a grammar highlight of 'the plan is ready'.
    """
    words = text.split()
    if not words or words[0].casefold() not in {"a", "an", "the"}:
        return text
    if len(words) < 3:
        return text
    # Keep the occupational compound as one noun phrase, not 'a customer'.
    if (len(words) >= 4 and [w.casefold() for w in words[1:4]] ==
            ["customer", "service", "representative"]):
        return " ".join(words[:4])
    # A postal "post office" is a known compound noun. Do not broadly mark
    # post as an adjective: "a post like yours" must remain "a post".
    if words[1].casefold() == "post" and words[2].casefold() == "office":
        return " ".join(words[:3])
    # A modifier is recognized only before the final noun. Unknown continuations
    # are intentionally omitted rather than teaching a false noun phrase.
    end = 2
    predicate_words = {
        "is", "are", "was", "were", "am", "has", "have", "had",
        "does", "did", "do", "will", "would", "can", "could",
        "starts", "started", "works", "worked", "goes", "went",
        "needs", "needed", "says", "said", "wants", "wanted",
        "looks", "looked", "seems", "seemed", "becomes", "became",
    }
    modifiers = {word.casefold() for word in EN_MODIFIERS}
    while (end < len(words)
           and words[end - 1].casefold() in modifiers
           and words[end].casefold() not in predicate_words):
        end += 1
    return " ".join(words[:end])

@lru_cache(maxsize=100000)
def make_hits(sentence, lang):
    """Find meaningful, context-aware spans with language-specific boundaries and balanced coverage."""
    vocab = JP_VOCAB if lang == "ja" else EN_VOCAB
    grammar = JP_GRAMMAR if lang == "ja" else EN_GRAMMAR
    candidates = []

    # Structural rules are ordered from specific constructions to broad patterns.
    # Earlier rules therefore win when spans have equal length and start position.
    for rule_index, (pattern, rule_meaning, rule_explanation) in enumerate(grammar):
        for match in re.finditer(pattern, sentence, re.I if lang == "en" else 0):
            # Each match needs its own note. Reusing a previously customized particle
            # note led to unrelated particles inheriting the wrong meaning.
            meaning, explanation = rule_meaning, rule_explanation
            term = match.group()
            if not term.strip():
                continue
            if lang == "en" and english_unsafe_sense(sentence, match.start(), match.end(), term):
                continue
            if lang == "en" and re.match(r"^a lot(?: of)?\b", term, re.I):
                continue  # A lot of is a quantifier, not an article+noun phrase
            if lang == "en" and term.casefold().startswith(("a ", "an ", "the ")):
                # Truncate to a plausible noun phrase before indexing/overlap
                # arbitration; preserve exact original sentence offsets.
                term = safe_english_article_phrase(term)
            if lang == "ja" and not japanese_safe_word_span(sentence, match.start(), match.start() + len(term), term, "grammar"):
                continue
            if lang == "ja" and term in {"か", "の", "は", "が", "を", "に", "で", "と", "へ", "から", "まで", "より", "だけ", "しか"}:
                particle_notes = {
                    "か": ("句末助词「か」：疑问", "放在句末标记疑问；若前面是「です」，两者合起来构成礼貌疑问「ですか」。"),
                    "の": ("助词「の」：所属／连接", "连接所属者与物品或名词与名词；例如「誰の傘」表示“谁的伞”。"),
                    "は": ("助词「は」：提示主题", "提示这句话正在谈论的对象，后面说明该对象的状态或相关信息。"),
                    "が": ("助词「が」：主语／关注对象", "标记句中被描述、发生动作或成为关注点的对象；具体功能要结合谓语理解。"),
                    "を": ("助词「を」：动作对象", "通常标记动作直接作用的对象，例如「本を読む」中的「本」。"),
                    "に": ("助词「に」：目标／时间／对象", "可标记到达点、时间或动作对象；此处需结合相邻词语判断。"),
                    "で": ("助词「で」：动作场所／手段", "常标记动作发生的场所或使用的手段，具体含义取决于句中动词。"),
                    "と": ("助词「と」：共同对象／引用", "可表示“和／与”，也可引出引用内容；需结合前后文判断。"),
                    "へ": ("助词「へ」：方向", "标记动作前往的方向或目的地。"),
                    "から": ("助词「から」：起点／原因", "可表示时间／空间的起点，也可表示原因；需结合前后词语区分。"),
                    "まで": ("助词「まで」：终点／范围", "表示时间、空间或数量上的终点。"),
                    "より": ("助词「より」：比较／起点", "常用来标记比较基准，也可表示起点。"),
                    "だけ": ("助词「だけ」：限定", "限定为该范围或数量，相当于“仅、只”。"),
                    "しか": ("助词「しか」：限定（接否定）", "后接否定形式，表示“只有、仅有”。"),
                }
                meaning, explanation = particle_notes[term]
                # Explain particles from their local construction and nearby predicate,
                # rather than special-casing one example sentence.
                left = sentence[max(0, match.start() - 8):match.start()]
                right = sentence[match.end():match.end() + 12]
                local = sentence[max(0, match.start() - 4):min(len(sentence), match.end() + 4)]
                if term == "の" and left and right:
                    # Sentence-final の can mark a gentle question or
                    # explanatory tone, not a noun-to-noun possessive.
                    if re.match(r"[。！？!?…]", right):
                        if re.search(r"(?:ない|した|った|[うくぐすつぬぶむるた])$", left):
                            meaning = "の：句末说明／轻问语气"
                            explanation = "句末「の」用于较柔和地提问或补充说明；并非名词所属。"
                        else:
                            # No next noun and no confidently recognized
                            # predicate: omit rather than call it ownership.
                            continue
                    # A predicate followed by のが／のは is nominalized:
                    # 学ぶのは / 食べるのが. It is not a possessive linker.
                    elif re.match(r"^(?:が|は|を|も)", right) and re.search(
                        r"(?:する|できる|して|した|なる|ない|かった|[うくぐすつぬぶむる])$", left):
                        meaning = "の：动作／状态名词化"
                        explanation = "「" + local + "」中的「の」把前面的动作或状态作为一个整体，再由后续助词引出描述；不是名词之间的所属关系。"
                    elif re.match(r"^(?:が|は|を|も)", right):
                        # 私のが好き can elide a noun; without a reliable
                        # predicate before の, avoid confidently calling it
                        # nominalization or simple noun-to-noun possession.
                        continue
                    else:
                        meaning = "の：连接名词／构成修饰关系"
                        explanation = "「" + local + "」中的「の」连接前后成分，常用于所属或限定；具体关系需要结合语境理解。"
                elif term == "が" and right.startswith(("、しかし", "、けれど", "、でも")) and left.endswith("い"):
                    meaning = "が：转折接续"
                    explanation = "前项描述与后项形成转折，这里的「が」是连接分句的接续助词，而不是标记主语。"
                elif term == "で" and right.startswith(("はない", "はありません", "はなかった")):
                    meaning = "ではない：否定判断的连接形式"
                    explanation = "这里的「で」属于「ではない」的否定判断表达，不能解释成动作发生的地点或手段。"
                elif term == "に" and re.search(r"(?:陰|中|上|下|前|後ろ|隣|近く|外|内|場所|部屋|駅|会社|学校|家|ここ|そこ|あそこ)に", sentence[max(0, match.start()-8):match.end()+1]) and re.search(r"(?:隠|置|座|立|住|入|向|着|行|来|戻|泊|残|止|並|書|貼|載|落)", right):
                    meaning = "に：动作地点／目的地"
                    explanation = "「" + local + "」中的「に」结合后面的动作动词，标记动作发生的位置或移动到达的地点；本句要按动词和地点词一起理解。"
                elif term == "を" and re.match(r"(?:隠|置|読|見|聞|話|食|飲|買|書|作|使|探|待|持|取|開|閉|始|終|確認|提出|変更|説明|連絡|対応|共有|申請|決|選|見せ|教え|手伝|知|思|考)", right):
                    meaning = "を：动作对象"
                    explanation = "「" + local + "」中的「を」标记后面动词所作用的对象；可与后面的动词连起来理解“对什么做了什么”。"
                elif term == "は" and left:
                    meaning = "は：提示主题"
                    explanation = "「" + left[-4:] + "は」中的「は」提示本句的谈话主题，后面的谓语或说明围绕这个主题展开。"
            candidates.append({
                "start": match.start(), "end": match.start() + len(term), "type": "grammar",
                "term": term, "meaning": meaning, "explanation": explanation,
                "rule_id": ("ja" if lang == "ja" else "en") + ".grammar." + str(rule_index + 1),
                "confidence": "rule", "rule_priority": len(grammar) - rule_index,
            })

    if lang == "en":
        # Productive indirect-object form of "leave a message": do not teach
        # 'leave = depart' in "Would you like to leave him a message?".
        for match in re.finditer(r"\bleave\s+(?:him|her|me|us|them|you)\s+a\s+message\b", sentence, re.I):
            candidates.append({
                "start": match.start(), "end": match.end(), "type": "vocabulary",
                "term": match.group(), "meaning": "给某人留言",
                "explanation": "leave + 人 + a message，给指定对象留言，是完整固定搭配。",
                "rule_id": "en.vocab.idiom.leave-recipient-a-message",
                "confidence": "curated-context", "rule_priority": len(vocab)+200,
            })

    for rule_index, (term, meaning, explanation) in enumerate(vocab):
        if lang == "ja" and (len(term) < 2 or term in {"です", "ます", "でした", "ました", "ください"}):
            continue
        # English lexicon entries must match whole words/phrases, never substrings
        # such as "he" inside "the" or "art" inside "party".
        pattern = re.escape(term)
        if lang == "en":
            pattern = r"(?<![A-Za-z])" + pattern + r"(?![A-Za-z])"
        for match in re.finditer(pattern, sentence, re.I if lang == "en" else 0):
            if lang == "en" and english_unsafe_sense(sentence, match.start(), match.end(), match.group(), kind="vocabulary"):
                continue
            if lang == "ja" and not japanese_safe_word_span(sentence, match.start(), match.end(), match.group()):
                continue
            actual_meaning, actual_explanation = meaning, explanation
            if lang == "ja" and term == "もの" and sentence[match.end():].startswith(("が言え", "がいえ")):
                continue  # ものが言えない = cannot speak, not a physical thing
            if lang == "en" and term.casefold() == "sorry" and re.match(r"^\s*[,!]", sentence[match.end():]):
                actual_meaning, actual_explanation = "抱歉／不好意思", "句首感叹语，用于道歉或打断；不是形容词“抱歉的”。"
            if lang == "en" and term.casefold() == "like" and re.search(r"\bwould(?:\s+you)?\s*$", sentence[:match.start()], re.I):
                actual_meaning, actual_explanation = "想要／愿意", "Would you like ...? 是征询对方意愿或邀请，不是单独表达“喜欢”。"
            candidates.append({
                "start": match.start(), "end": match.end(), "type": "vocabulary",
                "term": match.group(), "meaning": actual_meaning, "explanation": actual_explanation,
                "rule_id": ("ja" if lang == "ja" else "en") + ".vocab." + str(rule_index + 1),
                "confidence": "lexicon", "rule_priority": len(vocab) - rule_index,
            })

    if lang == "en":
        for rule_index, (lemma, meaning, explanation) in enumerate(vocab):
            for surface in english_surface_forms(lemma):
                if surface.casefold() == lemma.casefold():
                    continue
                pattern = r"(?<![A-Za-z])" + re.escape(surface) + r"(?![A-Za-z])"
                for match in re.finditer(pattern, sentence, re.I):
                    if english_unsafe_sense(sentence, match.start(), match.end(), match.group()):
                        continue
                    candidates.append({
                        "start": match.start(), "end": match.end(), "type": "vocabulary",
                        "term": match.group(), "meaning": meaning + "（原形 " + lemma + " 的词形变化）",
                        "explanation": "原形为 " + lemma + "；句中形式 " + match.group() + " 是其常见动词变化，具体时态需结合句子判断。原义：" + explanation,
                        "rule_id": "en.vocab.inflection." + str(rule_index + 1),
                        "confidence": "morphology", "rule_priority": len(vocab) - rule_index + 20,
                    })
    else:
        for rule_index, (lemma, meaning, explanation) in enumerate(vocab):
            for surface, (base, zh) in japanese_surface_forms(lemma).items():
                if surface == lemma:
                    continue
                for match in re.finditer(re.escape(surface), sentence):
                    if not japanese_safe_word_span(sentence, match.start(), match.end(), match.group()):
                        continue
                    candidates.append({
                        "start": match.start(), "end": match.end(), "type": "vocabulary",
                        "term": match.group(), "meaning": zh + "（原形：" + base + "）",
                        "explanation": "原形为「" + base + "」；句中「" + match.group() + "」是其活用形式。结合句中语境理解时态、礼貌程度或否定含义。",
                        "rule_id": "ja.vocab.inflection." + str(rule_index + 1),
                        "confidence": "morphology", "rule_priority": len(vocab) - rule_index + 20,
                    })

    # Resolve overlaps by preferring complete phrases, then specific rules, then grammar
    # over vocabulary only when both spans are otherwise equally strong.
    candidates.sort(key=lambda item: (
        item["start"], -(item["end"] - item["start"]),
        -item["rule_priority"], 0 if item["type"] == "grammar" else 1,
    ))
    non_overlapping = []
    for item in candidates:
        if any(item["start"] < old["end"] and item["end"] > old["start"] for old in non_overlapping):
            continue
        non_overlapping.append(item)

    # Avoid filling the card with particles or one annotation type. Keep at most four
    # vocabulary and four grammar highlights, then fill unused slots by span quality.
    selected = []
    for kind in ("vocabulary", "grammar"):
        kind_hits = [item for item in non_overlapping if item["type"] == kind]
        selected.extend(kind_hits[:4])
    # Do not refill unused slots from a type that has already reached its cap.
    # A card may have fewer than eight highlights when one annotation type has
    # fewer matches; readability and the per-type limits take precedence.
    return sorted(selected, key=lambda item: (item["start"], -(item["end"] - item["start"])))

def validate_annotation_rules():
    japanese = make_hits("これ誰の傘ですか？", "ja")
    english = make_hits("Whose umbrella is this?", "en")
    assert any(hit["term"] == "これ" and hit["type"] == "vocabulary" for hit in japanese), "Japanese example must highlight a meaningful vocabulary item"
    assert any(hit["term"] == "誰の傘" and hit["type"] == "grammar" for hit in japanese), "Japanese example must identify the ownership structure"
    assert any(hit["term"] == "ですか" and hit["type"] == "grammar" for hit in japanese), "Japanese example must identify polite question form"
    assert not any(hit["term"] in {"です", "か"} and hit["type"] == "vocabulary" for hit in japanese), "Polite ending/particle must not be vocabulary highlights"
    assert any(hit["term"].casefold() == "whose umbrella" and hit["type"] == "grammar" for hit in english), "English example must identify whose + noun"
    assert any(hit["term"].casefold() == "this" and hit["type"] == "vocabulary" for hit in english), "English example must highlight meaningful vocabulary"
    false_positive = make_hits("Thisness is rare.", "en")
    assert not any(hit["type"] == "vocabulary" and hit["term"].casefold() == "this" for hit in false_positive), "English vocabulary must not match inside a longer word"

    # Morphology and phrase coverage must work beyond the originally reported examples.
    english_inflected = make_hits("She tries to understand the difficult question.", "en")
    tries = next((hit for hit in english_inflected if hit["type"] == "vocabulary" and hit["term"].casefold() == "tries"), None)
    assert tries and "try" in tries["explanation"] and "原形" in tries["explanation"], "English inflections should link surface form to lemma"
    english_long_phrase = make_hits("They live in a very large office.", "en")
    assert any(hit["type"] == "grammar" and hit["term"].casefold() == "a very large office" for hit in english_long_phrase), "English noun phrase rules should cover multiple modifiers"
    japanese_inflected = make_hits("毎日ご飯を食べました。", "ja")
    tabemashita = next((hit for hit in japanese_inflected if hit["type"] == "vocabulary" and hit["term"] == "食べました"), None)
    assert tabemashita and "食べる" in tabemashita["explanation"], "Japanese inflections should link surface form to dictionary form"

    # A lexical substring must never become a standalone word or particle.
    jp_regression = make_hits("そいつの使い方が分からないんだ。", "ja")
    assert not any(hit["term"] == "いつ" for hit in jp_regression), "いつ inside そいつ is not a time word"
    assert not any(hit["term"] == "から" for hit in jp_regression), "から inside 分からない is not a particle"
    assert any(hit["term"] == "んだ" and hit["type"] == "grammar" for hit in jp_regression), "Explanation form んだ should be recognized"

    # A single sentence often contains several particles matched by the same
    # generic rule. Their meanings must be independent, not copied from the
    # previous particle or an earlier sentence.
    multi_particle = make_hits("学校から駅まで歩いて、会社で資料を確認します。", "ja")
    by_term = {hit["term"]: hit for hit in multi_particle if hit["type"] == "grammar"}
    for particle, expected_note in (("から", "起点"), ("まで", "终点"), ("で", "场所"), ("を", "对象")):
        if particle in by_term:
            assert expected_note in by_term[particle]["meaning"] or expected_note in by_term[particle]["explanation"], (
                particle + " must use its own particle explanation")
    assert "が" not in by_term or "が" in by_term["が"]["meaning"], "Particle notes must not leak between matches"
    en_predicate = make_hits("The meeting starts tomorrow.", "en")
    assert not any(hit["type"] == "grammar" and "starts" in hit["term"].lower() for hit in en_predicate), "English noun phrase must not swallow predicate"
    en_complex = make_hits("She visited a very large office today.", "en")
    assert any(hit["type"] == "grammar" and hit["term"].casefold() == "a very large office" for hit in en_complex), "Valid adjective chain must be kept"

    # Production regressions: no invented vocabulary and context-specific explanations.
    english_sentence = "Japan is a rich country."
    english_example = make_hits(english_sentence, "en")
    assert not any(hit["term"].casefold() == "try" for hit in english_example), "Never annotate vocabulary absent from the sentence"
    assert any(hit["type"] == "grammar" and hit["term"].casefold() == "a rich country" for hit in english_example), "Article grammar should cover the complete noun phrase, not just 'a rich'"
    english_article = next(hit for hit in english_example if hit["type"] == "grammar" and hit["term"].casefold() == "a rich country")
    assert "名词短语" in english_article["meaning"], "Article phrase explanation must identify the full noun phrase"

    japanese_sentence = "彼はドアの陰にそれを隠した。"
    japanese_example = make_hits(japanese_sentence, "ja")
    assert any(hit["type"] == "vocabulary" and hit["term"] == "それ" for hit in japanese_example), "Highlight vocabulary that actually occurs in the Japanese sentence"
    assert not any(hit["term"] == "try" for hit in japanese_example), "English vocabulary must never leak into Japanese annotations"
    assert any(hit["type"] == "grammar" and hit["term"] == "彼は" for hit in japanese_example), "Japanese topic phrase must be highlighted as a contextual grammar unit"
    for term, expected in (("の", "ドア"), ("に", "位置"), ("を", "对象")):
        hit = next((item for item in japanese_example if item["type"] == "grammar" and item["term"] == term), None)
        assert hit is not None, "Japanese sample must annotate contextual particle: " + term
        assert expected in hit["explanation"], "Particle explanation must fit its sentence context: " + term

    for language, sentence, hits in (("ja", "これ誰の傘ですか？", japanese), ("en", "Whose umbrella is this?", english)):
        assert len(hits) <= 8, language + " must respect the highlight limit"
        assert sum(hit["type"] == "vocabulary" for hit in hits) <= 4, language + " should not overfill vocabulary highlights"
        assert sum(hit["type"] == "grammar" for hit in hits) <= 4, language + " should not overfill grammar highlights"
        for hit in hits:
            assert sentence[hit["start"]:hit["end"]] == hit["term"], language + " highlight offset mismatch"
        ordered = sorted(hits, key=lambda hit: hit["start"])
        assert all(left["end"] <= right["start"] for left, right in zip(ordered, ordered[1:])), language + " highlights overlap"


def expansion(hits, kind, lang=None):
    output=[]; seen=set()
    for hit in hits:
        if hit["type"] != kind or hit["term"] in seen: continue
        seen.add(hit["term"])
        output.append({"term":hit["term"],"meaning":hit["meaning"],"explanation":hit["explanation"],"rule_id":hit.get("rule_id", "legacy"),"confidence":hit.get("confidence", "rule")})
        # Keep every displayed highlight explainable: make_hits caps sentence highlights at 8,
        # so expansion must not silently drop highlighted items after the fourth match.
        if len(output)>=8: break
    return output

def select_live_snapshot_candidate(source_cache=CACHE):
    """Explicit maintenance only: select a candidate from the supplied public exports."""
    validate_annotation_rules()
    sentence_archive=download(SENTENCES_URL,source_cache/"sentences.tar.bz2")
    links_archive=download(LINKS_URL,source_cache/"links.tar.bz2")
    sentences,chinese={},{}
    archive,rows=rows_in_tar(sentence_archive,"sentences.csv",SENTENCES_URL)
    try:
        for row in rows:
            if len(row)<3: continue
            sid,lang,sentence=row[0],row[1],norm(row[2])
            if lang == "jpn" and 6 <= len(sentence) <= 180: sentences[sid] = ("ja", sentence)
            elif lang == "eng" and 4 <= len(sentence) <= 180 and len(re.findall(r"\b[A-Za-z][A-Za-z'-]*\b", sentence)) >= 2: sentences[sid] = ("en", sentence)
            elif lang == "cmn" and 4 <= len(sentence) <= 180: chinese[sid] = sentence
    finally: archive.close()
    print("Loaded Tatoeba Japanese/English and Chinese sentences:",len(sentences),len(chinese))
    translations={}
    translation_ids={}
    archive,rows=rows_in_tar(links_archive,"links.csv",LINKS_URL)
    try:
        for row in rows:
            if len(row)<2: continue
            left,right=row[0],row[1]
            if left in chinese and right in sentences and right not in translations:
                translations[right] = chinese[left]
                translation_ids[right] = left
            elif right in chinese and left in sentences and left not in translations:
                translations[left] = chinese[right]
                translation_ids[left] = right
    finally: archive.close()
    print("Source sentences with direct Chinese translations:",len(translations))
    # Build the linked example index while both source archives are already
    # in memory. This avoids an extra download, a second archive scan, D1 reads,
    # or any AI-generated/unsourced translations.
    from lexicon_example_matching import choose_source_linked_examples, load_licensed_headwords
    examples = choose_source_linked_examples(sentences, translations, load_licensed_headwords())
    cards=[]
    for lang in ("ja","en"):
        candidates=[]; seen=set()
        for sid,(sentence_lang,sentence) in sentences.items():
            if sentence_lang!=lang or sid not in translations: continue
            key=sentence.casefold() if lang=="en" else sentence
            if key in seen: continue
            seen.add(key); candidates.append((sid,sentence,translations[sid]))
        pattern=JP_WORK if lang=="ja" else EN_WORK
        workplace=sorted((item for item in candidates if pattern.search(item[1])),key=lambda item:(len(item[1]),item[0]))
        daily=sorted((item for item in candidates if not pattern.search(item[1])),key=lambda item:(len(item[1]),item[0]))
        def eligible(items, limit):
            result=[]
            for item in items:
                kinds={hit["type"] for hit in make_hits(item[1],lang)}
                if {"vocabulary","grammar"}.issubset(kinds) and not any(
                hit["meaning"] in {"句中重点表达", "句子结构观察点", "句尾活用／表达观察点"}
                or "未识别到明确" in hit["explanation"]
                for hit in make_hits(item[1], lang)):
                    result.append(item)
                    if len(result)>=limit: break
            return result
        workplace=eligible(workplace,5000)
        daily=eligible(daily,5000)
        chosen=[(item,"职场语言") for item in workplace[:1500]]
        chosen += [(item,"日常句子") for item in daily[:5000-len(chosen)]]
        if len(chosen)<5000:
            used={entry[0][0] for entry in chosen}
            chosen += [(item,"职场语言") for item in workplace[1500:] if item[0] not in used][:5000-len(chosen)]
        if len(chosen)!=5000:
            raise RuntimeError("Need 5,000 distinct Tatoeba sentences with Chinese translations for "+lang+", got "+str(len(chosen)))
        for (sid,sentence,translation),category in chosen:
            cards.append({"id": lang + "-sentence-" + hashlib.sha1((lang+":"+sid).encode()).hexdigest()[:16],
                          "language": lang, "category": category, "sentence_id": sid,
                          "text": sentence, "translation_text": translation,
                          "translation_sentence_ids": [translation_ids[sid]],
                          "source_verification": "archive-exact", "link_verification": "direct-link-verified"})
    from freeze_tatoeba_snapshot import file_hash, source_pair
    from tatoeba_snapshot import LICENSE
    frozen_examples = {"ja": {}, "en": {}}
    for lang, entries in examples["languages"].items():
        for term, example in entries.items():
            pair = source_pair(lang, example["example"], example["example_meaning_zh"], example["example_source_url"])
            pair.update({"translation_sentence_ids": [translation_ids[pair["sentence_id"]]],
                         "source_verification": "archive-exact", "link_verification": "direct-link-verified"})
            frozen_examples[lang][term] = pair
    return {"schema_version": 1, "license": LICENSE,
            "captured_at": datetime.now(timezone.utc).isoformat(),
            "source_version": "explicit-upstream-reselection",
            "archives": [{"url": url, "sha256": file_hash(path), "bytes": path.stat().st_size}
                         for url,path in ((SENTENCES_URL,sentence_archive),(LINKS_URL,links_archive))],
            "cards": cards, "lexicon_examples": frozen_examples}


def annotate_frozen_cards(records):
    """Annotate the reviewed selection without changing sentence IDs or text."""
    cards = []
    for record in records:
        lang, sentence = record["language"], record["text"]
        hits = make_hits(sentence, lang)
        cards.append({"id":record["id"],"language":lang,"category":record["category"],"term":sentence,"reading":"",
          "meaning_zh":record["translation_text"],"explanation":"句子与中文示意来自 Tatoeba 社区贡献内容；高亮为辅助学习标注，请结合上下文理解。",
          "example":"","example_meaning_zh":"","example_source_url":"",
          "source_url":"https://tatoeba.org/en/sentences/show/"+record["sentence_id"],"source_type":"licensed","content_type":"sentence",
          "highlight_json":json.dumps(hits,ensure_ascii=False,separators=(",",":")),
          "vocabulary_expansion_json":json.dumps(expansion(hits,"vocabulary",lang),ensure_ascii=False,separators=(",",":")),
          "grammar_expansion_json":json.dumps(expansion(hits,"grammar",lang),ensure_ascii=False,separators=(",",":"))})
    return cards


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--refresh-snapshot-output", type=Path,
                        help="Explicitly reselect from upstream exports into a NEW candidate directory; never activate or deploy it")
    parser.add_argument("--source-cache-dir", type=Path,
                        help="Public export cache for explicit refresh only; use a new directory to fetch a later export")
    args = parser.parse_args()
    from tatoeba_snapshot import DEFAULT_MANIFEST, load_snapshot, write_snapshot, write_frozen_examples, write_immutable_fixture
    if args.refresh_snapshot_output:
        if (args.refresh_snapshot_output / "manifest.json").exists():
            parser.error("Candidate directory already has a manifest; refusing to replace it")
        candidate = select_live_snapshot_candidate(args.source_cache_dir or CACHE)
        manifest = write_snapshot(candidate, args.refresh_snapshot_output)
        current, _ = load_snapshot(DEFAULT_MANIFEST)
        old_ids = {row["id"] for row in current["cards"]}
        new_ids = {row["id"] for row in candidate["cards"]}
        print(json.dumps({"candidate": str(args.refresh_snapshot_output), "sha256": manifest["sha256"],
                          "added_ids": sorted(new_ids - old_ids), "removed_ids": sorted(old_ids - new_ids)}, ensure_ascii=False))
        print("Review candidate source pairs and ID changes. Existing snapshot, migrations, and production were not changed.")
        return
    if args.source_cache_dir:
        parser.error("--source-cache-dir is only valid with --refresh-snapshot-output")
    validate_annotation_rules()
    snapshot, snapshot_manifest = load_snapshot()
    cards = annotate_frozen_cards(snapshot["cards"])
    write_frozen_examples(snapshot, snapshot_manifest, ROOT / "scripts/.generated/lexicon-source-examples.json")
    if len({item["id"] for item in cards})!=10000: raise RuntimeError("Duplicate sentence IDs")
    print("Using hash-verified frozen public sources (offline):", snapshot_manifest["sha256"])
    # Public licensed learning content is generated at build time and served as
    # immutable, fingerprinted static assets. Viewing or changing the lesson
    # language must never read 5,000 rows from a user's D1 allowance.
    static_root = ROOT / "public/language-cards"
    static_root.mkdir(parents=True, exist_ok=True)
    manifest = {"version": 1, "source_snapshot_sha256": snapshot_manifest["sha256"]}
    for language in ("ja", "en"):
        language_cards = [item for item in cards if item["language"] == language]
        if len(language_cards) != 5000:
            raise RuntimeError("Public sentence corpus count mismatch for " + language)
        payload = json.dumps({"items": language_cards}, ensure_ascii=False, separators=(",", ":"))
        fingerprint = hashlib.sha256(payload.encode("utf-8")).hexdigest()[:16]
        filename = language + "." + fingerprint + ".json"
        (static_root / filename).write_text(payload + "\n", encoding="utf-8")
        manifest[language] = "/language-cards/" + filename
        # Do not accumulate old published asset versions in repeated local runs.
        for previous in static_root.glob(language + ".*.json"):
            if previous.name != filename:
                previous.unlink()
    (static_root / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("Generated public static language corpus: 5000 Japanese + 5000 English cards; D1 reads on lesson load: 0")
    columns=["id","language","category","term","reading","meaning_zh","explanation","example","example_meaning_zh","example_source_url","source_type","content_type","source_url","highlight_json","vocabulary_expansion_json","grammar_expansion_json"]
    lines=["-- Generated from Tatoeba community sentences and Chinese translations. Sentence URLs provide attribution.","-- Tatoeba data: CC BY 2.0 FR; see https://tatoeba.org/en/terms_of_use."]
    insert_prefix = "INSERT OR IGNORE INTO language_cards ("+", ".join(columns)+") VALUES"
    values=["("+", ".join(sql(item[column]) for column in columns)+")" for item in cards]
    for start in range(0,len(values),5):
        # Each batch is a separate SQL statement to stay below D1's statement-size limit.
        batch = values[start:start+5]
        lines.append(insert_prefix+"\n"+",\n".join(batch)+";")
    write_immutable_fixture(OUT, "\n".join(lines)+"\n")
    # 0081 may already have been applied in production before annotation fixes were made.
    # A new versioned migration is therefore required: INSERT OR IGNORE cannot repair
    # existing rows. 0082 refreshes the three annotation columns for every stable card ID.
    refresh = ["-- Refresh generated vocabulary/grammar annotations for existing sentence cards."]
    for item in cards:
        refresh.append(
            "UPDATE language_cards SET highlight_json = " + sql(item["highlight_json"]) +
            ", vocabulary_expansion_json = " + sql(item["vocabulary_expansion_json"]) +
            ", grammar_expansion_json = " + sql(item["grammar_expansion_json"]) +
            " WHERE id = " + sql(item["id"]) + " AND content_type = 'sentence';"
        )
    write_immutable_fixture(OUT_REFRESH, "\n".join(refresh)+"\n")
    write_immutable_fixture(OUT_REFRESH_LATEST, "\n".join(refresh)+"\n")
    # Refresh existing sentence annotations in place on production. This does not
    # delete/reinsert cards, so spaced-repetition and mastery records are preserved.
    # Only matching IDs are changed; newly eligible sentences are NOT inserted.
    precision = [
        "-- In-place repair of existing Tatoeba sentence annotations.",
        "-- Only update annotation columns; personal study history stays untouched.",
    ] + refresh[1:]
    write_immutable_fixture(OUT_PRECISION_REFRESH, "\n".join(precision)+"\n")

    # Existing IDs must be updated in place. A delete/re-insert destroys
    # language_card_reviews through ON DELETE CASCADE even when mastery is restored.
    # Keep unrelated or removed-source IDs rather than silently erasing study history.
    # The deployment validator must flag unexpected corpus counts for manual review.
    rebuild = [
        "-- Update licensed sentence content without deleting cards or personal history.",
        "-- Existing mastery and spaced-repetition records are retained for every ID.",
    ]
    upsert_columns = ", ".join(col + " = excluded." + col for col in columns if col != "id")
    upsert_prefix = "INSERT INTO language_cards (" + ", ".join(columns) + ") VALUES"
    for start in range(0, len(values), 5):
        batch = values[start:start+5]
        rebuild.append(upsert_prefix + "\n" + ",\n".join(batch) + " ON CONFLICT(id) DO UPDATE SET " + upsert_columns + ";")
    write_immutable_fixture(OUT_REBUILD, "\n".join(rebuild) + "\n")

    # Whole-corpus quality summary: every accepted card must have concrete, non-overlapping
    # source spans and non-placeholder explanations. Fail closed if any generic filler leaks in.
    quality = {"ja": {"vocabulary": 0, "grammar": 0}, "en": {"vocabulary": 0, "grammar": 0}}
    for card in cards:
        sentence = card["term"]
        highlights = json.loads(card["highlight_json"])
        for hit in highlights:
            if sentence[hit["start"]:hit["end"]] != hit["term"]:
                raise RuntimeError("Invalid highlight offsets for " + card["id"])
            if hit["meaning"] in {"句中重点表达", "句子结构观察点", "句尾活用／表达观察点"} or "未识别到明确" in hit["explanation"]:
                raise RuntimeError("Placeholder annotation detected for " + card["id"])
            quality[card["language"]][hit["type"]] += 1
        ordered_hits = sorted(highlights, key=lambda hit: hit["start"])
        for left, right in zip(ordered_hits, ordered_hits[1:]):
            if left["end"] > right["start"]:
                raise RuntimeError("Overlapping highlights for " + card["id"])
        for kind, column in (("vocabulary", "vocabulary_expansion_json"), ("grammar", "grammar_expansion_json")):
            expansions = json.loads(card[column])
            if not expansions:
                raise RuntimeError("Missing " + kind + " explanation for " + card["id"])
            highlighted_terms = {hit["term"] for hit in highlights if hit["type"] == kind}
            if not highlighted_terms.issubset({entry["term"] for entry in expansions}):
                raise RuntimeError("Unexplained " + kind + " highlight for " + card["id"])
    print("Generated annotation refresh migration for existing sentence cards in",OUT_REFRESH)
    print("Generated latest Japanese annotation refresh migration in",OUT_REFRESH_LATEST)
if __name__=="__main__": main()
