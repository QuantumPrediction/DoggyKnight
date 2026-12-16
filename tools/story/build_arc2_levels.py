#!/usr/bin/env python3
"""第二部(第七章起)的關卡與章節資料檔:由下面的表產生 data/levels/level_<章>_<關>.tres 與 chapter_<章>.tres。

寫法和前六章手寫的 .tres 一樣(沒有 uid),方便看 diff。改了表之後重新執行一次,再跑 tools/run_tests.sh line_b。
敵人、場景都沿用既有素材;難度倍率在 data/enemies/difficulty_scaling.tres,章的外觀與關數在
data/levels/chapter_looks.tres(改關數時兩邊要一起改)。
用法:python3 tools/story/build_arc2_levels.py
"""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data/levels"

# 一波 = [(敵人, 數量, 延遲秒, 隊形)]
CHAPTERS = {
    7: {
        "camp_after": [1],
        "companions": ["bulldog", "lancelot"],
        "levels": [
            {   # 7-1 麥田:打轉的鴉群
                # 份量對照第六章實際的關卡(敵人生命 × 章倍率 × 關卡遞增):6-1 約 1,500、6-2 約 1,850、6-3 約 2,200。
                # 第七章的小怪是第一章的雜兵(經驗少、數量容易堆太多),而每章都從 1 級開始,所以:
                # 每關的敵人數量壓在 14 至 17 隻、烏鴉(很快)一次最多三隻、放在每波後段。
                # 試玩機器人:原本「一開場七隻烏鴉」與「二十多隻稻草人」的編排,法師在 7-1 都倒下二三十次。
                "background": "wheat_field", "par": 68.0, "budget": 34,
                "waves": [
                    [("scarecrow", 2, 0.0, "line_top"), ("crow", 1, 5.0, "corners")],
                    [("scarecrow_archer", 2, 0.0, "line_top"), ("scarecrow", 2, 3.0, "edges"), ("crow", 2, 7.0, "corners")],
                    [("scarecrow_elite", 1, 0.0, "line_top"), ("scarecrow", 2, 3.0, "edges"), ("crow", 2, 7.0, "corners")],
                ],
            },
            {   # 7-2 烏鴉之林:被抓走的烏鴉
                "background": "crow_forest", "par": 82.0, "budget": 40,
                "waves": [
                    [("armored_husk", 1, 0.0, "line_top"), ("crow", 2, 4.0, "corners")],
                    [("scarecrow_archer", 2, 0.0, "edges"), ("scarecrow", 2, 3.0, "line_top"), ("crow", 2, 7.0, "corners")],
                    [("scarecrow_elite", 1, 0.0, "line_top"), ("scarecrow_archer", 1, 3.0, "edges"), ("crow", 3, 6.0, "surround")],
                    [("armored_husk", 1, 0.0, "line_top"), ("scarecrow", 1, 3.0, "edges"), ("crow", 1, 6.0, "corners")],
                ],
            },
            {   # 7-3 鴉群法庭
                "background": "meadow", "par": 92.0, "budget": 46,
                "waves": [
                    [("scarecrow_elite", 2, 0.0, "line_top"), ("crow", 2, 5.0, "corners")],
                    [("scarecrow_archer", 3, 0.0, "line_top"), ("armored_husk", 1, 3.0, "edges"), ("crow", 3, 7.0, "surround")],
                    [("armored_husk", 1, 0.0, "line_top"), ("scarecrow_elite", 1, 3.0, "edges"), ("scarecrow", 2, 5.0, "edges"),
                     ("crow", 2, 8.0, "corners")],
                ],
            },
            {   # 7-4 山丘:鴉王
                "background": "sword_stone", "par": 84.0, "budget": 52, "boss": True,
                "waves": [[("crow_king", 1, 0.0, "line_top")]],
            },
        ],
    },
    8: {
        "camp_after": [1],
        "companions": ["bulldog", "lancelot"],
        "field_music": "field_3", "boss_music": "boss_3",
        "levels": [
            {   # 8-1 迷霧湖畔:湖畔的爪印
                # 小怪是第三章的:影子狼(耐打、會撲)、狐火(一碰就散)、石像鬼、魔法書。份量同樣對照第六章,
                # 每關 12 至 16 隻;狐火放在每波後段當點綴,不和影子狼同時一大群出現。
                # 8-1 的經驗值合計 26(升 2 級):再多一隻石像鬼就會連升 3 級,超出「一般關升 1 至 2 級」的節奏。
                "background": "misty_lake", "par": 68.0, "budget": 34,
                "waves": [
                    [("shadow_wolf", 1, 0.0, "line_top"), ("gargoyle", 1, 2.0, "edges"), ("foxfire", 3, 5.0, "edges")],
                    [("shadow_wolf", 2, 0.0, "edges")],
                    [("shadow_wolf", 2, 0.0, "corners"), ("spellbook", 1, 3.0, "line_top"), ("foxfire", 2, 6.0, "surround")],
                ],
            },
            {   # 8-2 妖精森林:越界的狼群
                "background": "fairy_forest", "par": 86.0, "budget": 40,
                "waves": [
                    [("gargoyle", 2, 0.0, "line_top"), ("foxfire", 3, 3.0, "edges")],
                    [("shadow_wolf", 2, 0.0, "edges"), ("spellbook", 1, 3.0, "line_top")],
                    [("shadow_wolf", 2, 0.0, "corners"), ("gargoyle", 1, 4.0, "edges"), ("foxfire", 2, 6.0, "surround")],
                    [("armored_husk", 1, 0.0, "line_top"), ("shadow_wolf", 1, 3.0, "edges")],
                ],
            },
            {   # 8-3 摩根娜之塔:塔下的試煉
                "background": "morgana_tower", "par": 96.0, "budget": 46,
                "waves": [
                    [("shadow_wolf", 2, 0.0, "line_top"), ("spellbook", 1, 3.0, "edges"), ("foxfire", 2, 5.0, "edges")],
                    [("gargoyle", 2, 0.0, "edges"), ("shadow_wolf", 1, 3.0, "corners"), ("foxfire", 3, 6.0, "surround")],
                    [("armored_husk", 1, 0.0, "line_top"), ("shadow_wolf", 1, 3.0, "edges"), ("foxfire", 2, 5.0, "corners"),
                     ("spellbook", 1, 8.0, "line_top")],
                ],
            },
            {   # 8-4 月光石陣:月狼王
                "background": "stone_circle", "par": 90.0, "budget": 52, "boss": True,
                "waves": [[("moon_wolf", 1, 0.0, "line_top")]],
            },
        ],
    },
    9: {
        "camp_after": [1],
        "companions": ["bulldog", "tristan"],
        "field_music": "field_4", "boss_music": "boss_4",
        "levels": [
            {   # 9-1 黃金海灘:滿地的泡泡
                # 小怪是第四章的:螃蟹(橫著衝)、電電水母(慢,但會放電圈),加少量烏鴉、稻草人弓兵與空盔甲。
                # 每關的經驗值都算過(9-1 合計 26、9-2 37、9-3 48):每關升 1 至 2 級。
                "background": "golden_beach", "par": 68.0, "budget": 34,
                "waves": [
                    [("crab", 2, 0.0, "line_top"), ("crow", 2, 4.0, "corners")],
                    [("jellyfish", 2, 0.0, "edges"), ("crab", 1, 3.0, "line_top")],
                    [("crab", 2, 0.0, "corners"), ("jellyfish", 1, 3.0, "line_top")],
                ],
            },
            {   # 9-2 珊瑚礁:不睡覺的女皇
                "background": "coral_reef", "par": 88.0, "budget": 40,
                "waves": [
                    [("jellyfish", 2, 0.0, "line_top"), ("crab", 2, 3.0, "edges")],
                    [("crab", 2, 0.0, "edges"), ("scarecrow_archer", 2, 3.0, "line_top")],
                    [("jellyfish", 2, 0.0, "corners"), ("crab", 1, 4.0, "edges"), ("crow", 2, 6.0, "surround")],
                    [("armored_husk", 1, 0.0, "line_top")],
                ],
            },
            {   # 9-3 沉沒之城:泡泡的裂縫
                "background": "sunken_city", "par": 100.0, "budget": 46,
                "waves": [
                    [("crab", 2, 0.0, "line_top"), ("jellyfish", 2, 3.0, "edges"), ("crow", 2, 6.0, "corners")],
                    [("scarecrow_archer", 2, 0.0, "line_top"), ("crab", 2, 3.0, "corners"), ("jellyfish", 2, 6.0, "edges")],
                    [("armored_husk", 1, 0.0, "line_top"), ("crab", 2, 3.0, "edges"), ("jellyfish", 2, 6.0, "corners"),
                     ("crow", 2, 8.0, "surround")],
                ],
            },
            {   # 9-4 沉沒宮殿:水母女皇
                "background": "sunken_palace", "par": 92.0, "budget": 52, "boss": True,
                "waves": [[("jellyfish_queen", 1, 0.0, "line_top")]],
            },
        ],
    },
    10: {
        "camp_after": [1],
        "companions": ["bulldog", "gawain"],
        "field_music": "field_2", "boss_music": "boss_2",
        "levels": [
            {   # 10-1 城堡中庭:發燙的城
                # 外觀借第二章(城堡);最後兩關往下走:阿瓦隆之門的場景當「地底的門」、水晶洞窟是蒼焰所在。
                # 小怪:火蜥蜴(第五章)、石像鬼、魔法書;門前是空盔甲的回聲與影子騎士。經驗值合計 25 / 30 / 32。火蜥蜴和魔法書在高倍率下最痛(機器人第一、二輪),所以 10-1 只放 4 隻火蜥蜴,10-2 只放 2 隻火蜥蜴、2 本魔法書,而且不在第一波同時出現。
                "background": "castle_courtyard", "par": 70.0, "budget": 34,
                "waves": [
                    [("crow", 2, 0.0, "line_top"), ("salamander", 1, 4.0, "edges")],
                    [("gargoyle", 1, 0.0, "line_top"), ("salamander", 2, 3.0, "edges")],
                    [("salamander", 1, 0.0, "corners"), ("gargoyle", 2, 3.0, "line_top"), ("crow", 2, 6.0, "corners")],
                ],
            },
            {   # 10-2 王家圖書館:書架後的樓梯
                "background": "royal_library", "par": 90.0, "budget": 40,
                "waves": [
                    [("gargoyle", 2, 0.0, "line_top"), ("spellbook", 1, 3.0, "edges")],
                    [("salamander", 1, 0.0, "edges"), ("gargoyle", 1, 3.0, "line_top"), ("crow", 2, 6.0, "corners")],
                    [("spellbook", 1, 0.0, "line_top"), ("salamander", 1, 3.0, "corners"), ("gargoyle", 1, 5.0, "edges")],
                    [("armored_husk", 1, 0.0, "line_top")],
                ],
            },
            {   # 10-3 地底的門:空盔甲
                "background": "avalon_gate", "par": 100.0, "budget": 46,
                "waves": [
                    [("shadow_knight", 2, 0.0, "line_top"), ("echo_black_knight", 1, 3.0, "edges")],
                    [("echo_black_knight", 2, 0.0, "surround"), ("salamander", 2, 4.0, "edges")],
                    [("shadow_knight", 1, 0.0, "line_top"), ("echo_black_knight", 1, 3.0, "edges"), ("salamander", 2, 6.0, "corners"),
                     ("armored_husk", 1, 8.0, "line_top")],
                ],
            },
            {   # 10-4 水晶洞窟:蒼焰蜥王(全劇最後一關,四位同伴到齊)
                "background": "crystal_cave", "par": 96.0, "budget": 52, "boss": True,
                "companions": ["bulldog", "lancelot", "tristan", "gawain"],
                "waves": [[("azure_salamander", 1, 0.0, "line_top")]],
            },
        ],
    },
}


def level_text(chapter: int, number: int, spec: dict, companions: list[str]) -> str:
    out = ['[gd_resource type="Resource" script_class="LevelData" format=3]', "",
           '[ext_resource type="Script" path="res://core/data/level_data.gd" id="1_level"]',
           '[ext_resource type="Script" path="res://core/data/wave_data.gd" id="2_wave"]',
           '[ext_resource type="Script" path="res://core/data/spawn_entry.gd" id="3_spawn"]',
           f'[ext_resource type="PackedScene" path="res://assets/backgrounds/{spec["background"]}.tscn" id="4_bg"]',
           f'[ext_resource type="Resource" path="res://data/story/c{chapter}l{number}_before.tres" id="5_before"]',
           f'[ext_resource type="Resource" path="res://data/story/c{chapter}l{number}_after.tres" id="6_after"]']
    waves = []
    for w, wave in enumerate(spec["waves"], 1):
        refs = []
        for s, (enemy, count, delay, pattern) in enumerate(wave, 1):
            sid = f"wave{w}_spawn{s}"
            refs.append(f'SubResource("{sid}")')
            out += ["", f'[sub_resource type="Resource" id="{sid}"]', 'script = ExtResource("3_spawn")',
                    f'enemy_id = &"{enemy}"', f"count = {count}", f"delay = {delay}", f'pattern = &"{pattern}"']
        out += ["", f'[sub_resource type="Resource" id="wave{w}"]', 'script = ExtResource("2_wave")',
                f'spawns = Array[ExtResource("3_spawn")]([{", ".join(refs)}])']
        waves.append(f'SubResource("wave{w}")')
    names = ", ".join(f'&"{c}"' for c in spec.get("companions", companions))
    out += ["", "[resource]", 'script = ExtResource("1_level")', f'id = &"{chapter}-{number}"',
            f'display_name = "LEVEL_{chapter}_{number}"',
            f'waves = Array[ExtResource("2_wave")]([{", ".join(waves)}])',
            f'is_boss = {"true" if spec.get("boss") else "false"}',
            f"companions = Array[StringName]([{names}])", 'background = ExtResource("4_bg")',
            f'par_time = {spec["par"]}', f'damage_budget = {spec["budget"]}',
            'story_before = ExtResource("5_before")', 'story_after = ExtResource("6_after")']
    if spec.get("music"):
        out.append(f'music = &"{spec["music"]}"')
    out.append("")
    return "\n".join(out)


def chapter_text(chapter: int, spec: dict) -> str:
    count = len(spec["levels"])
    out = ['[gd_resource type="Resource" script_class="ChapterData" format=3]', "",
           '[ext_resource type="Script" path="res://game/flow/chapter_data.gd" id="1_chapter"]',
           '[ext_resource type="Script" path="res://core/data/level_data.gd" id="8_level"]']
    refs = []
    for n in range(1, count + 1):
        out.append(f'[ext_resource type="Resource" path="res://data/levels/level_{chapter}_{n}.tres" id="{n + 1}_l{n}"]')
        refs.append(f'ExtResource("{n + 1}_l{n}")')
    out += [f'[ext_resource type="Resource" path="res://data/story/c{chapter}_prologue.tres" id="9_prologue"]',
            f'[ext_resource type="Resource" path="res://data/story/c{chapter}_teaser.tres" id="10_teaser"]',
            "", "[resource]", 'script = ExtResource("1_chapter")', f"number = {chapter}",
            f'display_name = "CHAPTER_{chapter}"',
            f'levels = Array[ExtResource("8_level")]([{", ".join(refs)}])',
            f'camp_after = Array[int]({spec["camp_after"]})',
            'prologue = ExtResource("9_prologue")', 'teaser = ExtResource("10_teaser")']
    if "field_music" in spec:
        out += [f'field_music = &"{spec["field_music"]}"', f'boss_music = &"{spec["boss_music"]}"']
    out.append("")
    return "\n".join(out)


if __name__ == "__main__":
    for chapter, spec in CHAPTERS.items():
        for number, level in enumerate(spec["levels"], 1):
            if "field_music" in spec:      # 和第一部一樣,每關寫明曲子(章的 field_music / boss_music 是後備)
                level = dict(level, music=spec["boss_music"] if level.get("boss") else spec["field_music"])
            (OUT / f"level_{chapter}_{number}.tres").write_text(level_text(chapter, number, level, spec["companions"]), encoding="utf-8")
        (OUT / f"chapter_{chapter}.tres").write_text(chapter_text(chapter, spec), encoding="utf-8")
        print(f"第 {chapter} 章:{len(spec['levels'])} 關")
