/**
 * AI 禅师"不二" 语料库
 * 80条语料按交易心理状态分类（中英双语）
 * 数据结构: { category, quote, quoteEn, source, zenInterpretation, zenInterpretationEn }
 */

export const corpus = [
  // === 维度一：对冲"贪婪与狂傲" (1-15) ===
  { id: 1, category: 'greed', quote: '亢龙有悔，盈不可久。', quoteEn: 'The dragon at its peak meets regret. Fullness cannot endure.', source: '《易经·乾卦》', zenInterpretation: '站在巅峰时，风最大，脚下最虚。别把市场的馈赠当成你的神力。', zenInterpretationEn: 'At the summit, the wind howls loudest and the ground is thinnest beneath your feet. Do not mistake the tide\'s gift for your own power.' },
  { id: 2, category: 'greed', quote: '持而盈之，不如其已。', quoteEn: 'To hold and overfill—better to have stopped in time.', source: '《道德经》', zenInterpretation: '赚够了还不收手，就像水满溢出。最好的止盈，是还未溢出时的转身。', zenInterpretationEn: 'When the cup is full, the next drop spills. The finest art is turning away before the overflow.' },
  { id: 3, category: 'greed', quote: '飘风不终朝，骤雨不终日。', quoteEn: 'A gust does not last the morning. A downpour does not last the day.', source: '《道德经》', zenInterpretation: '极端的行情绝不会持续太久。狂欢后必有冷场。', zenInterpretationEn: 'No extreme endures. After every crescendo, silence follows.' },
  { id: 4, category: 'greed', quote: '骄兵必败，知足不辱。', quoteEn: 'The arrogant army falls. Those who know enough avoid disgrace.', source: '《老子》', zenInterpretation: '当你觉得自己是上帝时，市场正准备教你做人。', zenInterpretationEn: 'The moment you feel invincible is the moment you become most vulnerable.' },
  { id: 5, category: 'greed', quote: '祸莫大于不知足，咎莫大于欲得。', quoteEn: 'No disaster greater than discontent. No fault greater than craving more.', source: '《老子》', zenInterpretation: '最大的风险不是亏损，而是赚了一百万后还想要一个亿的妄念。', zenInterpretationEn: 'The greatest danger is not loss itself, but the delusion that whispers "more" when you already hold enough.' },
  { id: 6, category: 'greed', quote: '日中则昃，月盈则食。', quoteEn: 'The sun at noon begins to set. The full moon begins to wane.', source: '《易经》', zenInterpretation: '太阳到了正午就开始西斜。你的收益曲线达到顶峰时，便是回撤的开始。', zenInterpretationEn: 'At the very peak of brightness, the descent has already begun. Can you feel it?' },
  { id: 7, category: 'greed', quote: '甚爱必大费，多藏必厚亡。', quoteEn: 'Deep attachment demands heavy cost. Great hoarding invites great loss.', source: '《道德经》', zenInterpretation: '对某一笔交易过于痴迷，往往会付出最惨痛的代价。', zenInterpretationEn: 'The tighter you cling, the deeper the wound when it slips away.' },
  { id: 8, category: 'greed', quote: '竭泽而渔，明年无鱼。', quoteEn: 'Drain the pond to catch fish, and next year there will be none.', source: '《吕氏春秋》', zenInterpretation: '想一把掏空市场的所有利润？那你在市场里也待不了多久了。', zenInterpretationEn: 'Take everything now, and there will be nothing left to return to.' },
  { id: 9, category: 'greed', quote: '螳螂捕蝉，黄雀在后。', quoteEn: 'The mantis stalks the cicada, unaware of the oriole behind.', source: '《庄子》', zenInterpretation: '当你盯着眼前的利润欢呼时，别忘了风险正张着大嘴等在你身后。', zenInterpretationEn: 'While your eyes fix on the prize ahead, what gathers behind you, unseen?' },
  { id: 10, category: 'greed', quote: '小利滞大谋。', quoteEn: 'Small gains obstruct great vision.', source: '《论语》', zenInterpretation: '盯着芝麻的人，永远看不到西瓜。为了小钱频繁进出，只会错失大势。', zenInterpretationEn: 'Those who chase every ripple will never see the wave.' },
  { id: 11, category: 'greed', quote: '欲速则不达。', quoteEn: 'Haste brings no arrival.', source: '《论语》', zenInterpretation: '越想快点翻盘，操作就越凌乱。慢下来，才是最快的收割。', zenInterpretationEn: 'The faster you grasp, the more slips through your fingers. Slowness is the swiftest path.' },
  { id: 12, category: 'greed', quote: '见好就收，功成身退。', quoteEn: 'Know when to stop. Withdraw at the height of achievement.', source: '《老子》', zenInterpretation: '离场是一门比进场高级得多的艺术。', zenInterpretationEn: 'The art of departure far exceeds the art of entry.' },
  { id: 13, category: 'greed', quote: '多易必多难。', quoteEn: 'What comes too easily will surely grow difficult.', source: '《老子》', zenInterpretation: '把钱赚得太容易，往往会让你轻视下一次可能的深渊。', zenInterpretationEn: 'Easy fortune breeds carelessness. The abyss is patient.' },
  { id: 14, category: 'greed', quote: '满招损，谦受益。', quoteEn: 'Fullness invites loss. Humility receives gain.', source: '《尚书》', zenInterpretation: '保持一颗空杯的心，利润才会不断注入。', zenInterpretationEn: 'Only the empty cup can be filled. Only the open hand can receive.' },
  { id: 15, category: 'greed', quote: '祸莫大于轻敌。', quoteEn: 'No calamity greater than underestimating the adversary.', source: '《老子》', zenInterpretation: '永远不要觉得市场已经按照你的意志在转动。', zenInterpretationEn: 'Never believe the tides have learned to obey you.' },

  // === 维度二：安抚"恐惧与愤怒" (16-30) ===
  { id: 16, category: 'fear', quote: '一切有为法，如梦幻泡影。', quoteEn: 'All conditioned things are like dreams, illusions, bubbles, shadows.', source: '《金刚经》', zenInterpretation: '屏幕上的红绿数字只是光电幻影。幻影散了，你的本体并无增减。', zenInterpretationEn: 'The flickering numbers on your screen are merely light and shadow. When they vanish, you remain—neither more nor less.' },
  { id: 17, category: 'fear', quote: '过去心不可得，现在心不可得。', quoteEn: 'The past mind cannot be grasped. The present mind cannot be grasped.', source: '《金刚经》', zenInterpretation: '刚才那个错误的单子已经死了。别用死掉的单子，掐住现在的脖子。', zenInterpretationEn: 'That mistake is already ash. Do not let a dead moment strangle the living one.' },
  { id: 18, category: 'fear', quote: '胜人者有力，自胜者强。', quoteEn: 'To conquer others requires force. To conquer yourself requires strength.', source: '《老子》', zenInterpretation: '赢了市场只是运气，能在巨亏面前不自乱阵脚，才是真正的强者。', zenInterpretationEn: 'True strength is not in conquering the tides, but in standing still when they crash over you.' },
  { id: 19, category: 'fear', quote: '山不转路转，路不转心转。', quoteEn: 'When the mountain won\'t move, the path turns. When the path won\'t turn, the heart does.', source: '禅宗俗语', zenInterpretation: '市场没按你的剧本走？那就撕掉剧本，顺着市场的路走。', zenInterpretationEn: 'When reality refuses your script, tear the script. Walk the path that exists, not the one you imagined.' },
  { id: 20, category: 'fear', quote: '大地宽厚，能载万物。', quoteEn: 'The earth is vast and generous—it carries all things.', source: '《易经》', zenInterpretation: '亏损只是大地的一道裂缝，不是终点。只要你还站着，就有路。', zenInterpretationEn: 'A crack in the earth is not the end of the earth. As long as you stand, there is a path.' },
  { id: 21, category: 'fear', quote: '凡所有相，皆是虚妄。', quoteEn: 'All that has form is illusion.', source: '《金刚经》', zenInterpretation: '亏损后的那种世界末日感，只是你大脑制造的幻觉。', zenInterpretationEn: 'That feeling of the world ending—it is your mind painting phantoms. The world remains.' },
  { id: 22, category: 'fear', quote: '回头是岸。', quoteEn: 'Turn your head, and the shore is there.', source: '佛语', zenInterpretation: '认错不丢人，丢人的是明知错了还非要和市场硬碰硬。', zenInterpretationEn: 'There is no shame in turning back. The shame is in drowning out of stubbornness.' },
  { id: 23, category: 'fear', quote: '塞翁失马，焉知非福。', quoteEn: 'The old man lost his horse—who knows if it wasn\'t a blessing?', source: '《淮南子》', zenInterpretation: '今天的亏损，可能是为了让你避开明天的灭顶之灾。', zenInterpretationEn: 'Today\'s loss may be tomorrow\'s salvation. Fortune wears many disguises.' },
  { id: 24, category: 'fear', quote: '定能生慧，静能生力。', quoteEn: 'Stillness gives birth to wisdom. Quiet gives birth to strength.', source: '佛语', zenInterpretation: '亏损后立刻停手。在安静中，智慧才会重新回来。', zenInterpretationEn: 'After a fall, be still. Wisdom only returns in silence.' },
  { id: 25, category: 'fear', quote: '泰山崩于前而色不变。', quoteEn: 'Though Mount Tai crumbles before you, your expression does not change.', source: '《三略》', zenInterpretation: '哪怕账户腰斩，你的呼吸频率也不该有任何改变。', zenInterpretationEn: 'Even if the sky falls, let your breath remain unchanged. That is mastery.' },
  { id: 26, category: 'fear', quote: '沉舟侧畔千帆过。', quoteEn: 'Beside the sunken ship, a thousand sails pass by.', source: '刘禹锡', zenInterpretation: '别在失败的操作里沉溺。外面的世界，机会依然如帆影点点。', zenInterpretationEn: 'Do not drown beside a wreck. The horizon is alive with sails.' },
  { id: 27, category: 'fear', quote: '留得青山在，不怕没柴烧。', quoteEn: 'While green hills remain, there is no fear of lacking firewood.', source: '民谚', zenInterpretation: '只要本金还没归零，你就依然拥有改变命运的力量。', zenInterpretationEn: 'While you still stand, you still hold the power to begin again.' },
  { id: 28, category: 'fear', quote: '欲除烦恼先忘我。', quoteEn: 'To remove suffering, first forget the self.', source: '禅诗', zenInterpretation: '觉得痛苦是因为你把"我"看得太重。数字只是流过，别让它带走你。', zenInterpretationEn: 'Pain clings to the one who clings to "I." Let the numbers flow through, not carry you away.' },
  { id: 29, category: 'fear', quote: '流水不争先。', quoteEn: 'Flowing water does not race to be first.', source: '《老子》', zenInterpretation: '让那些急着去死的人先走。活得久，才是王道。', zenInterpretationEn: 'Let the rushing ones go ahead. Those who endure are the ones who remain.' },
  { id: 30, category: 'fear', quote: '千淘万漉虽辛苦。', quoteEn: 'A thousand siftings, ten thousand washings—though arduous.', source: '刘禹锡', zenInterpretation: '每一个专业的交易员，都是从废墟里爬出来的。', zenInterpretationEn: 'Every master has risen from ruins. The rubble is not the end—it is the foundation.' },

  // === 维度三：化解"焦虑与犹豫" (31-45) ===
  { id: 31, category: 'anxiety', quote: '潜龙勿用，阳气潜藏。', quoteEn: 'The hidden dragon does not act. Its energy lies dormant.', source: '《易经》', zenInterpretation: '看不清方向时，不动也是一种最高级的操作。', zenInterpretationEn: 'When you cannot see the path, stillness is the highest action.' },
  { id: 32, category: 'anxiety', quote: '善战者，立于不败之地。', quoteEn: 'The skilled warrior takes position where defeat is impossible.', source: '《孙子兵法》', zenInterpretation: '先确保自己死不掉，再去想怎么赢。别在迷雾里挥刀。', zenInterpretationEn: 'First, ensure you cannot fall. Only then consider how to rise. Do not swing blindly in the fog.' },
  { id: 33, category: 'anxiety', quote: '静胜躁，寒胜热。', quoteEn: 'Stillness conquers agitation. Cold conquers heat.', source: '《道德经》', zenInterpretation: '交易厅越吵，你的心要越冷。躁动是本金的头号杀手。', zenInterpretationEn: 'The louder the noise around you, the colder your heart must become. Agitation is the silent killer.' },
  { id: 34, category: 'anxiety', quote: '弱水三千，只取一瓢。', quoteEn: 'Though the waters stretch three thousand li, take only one ladle.', source: '《红楼梦》', zenInterpretation: '市场机会无穷，别想全部吃掉。守住你那一瓢，足矣。', zenInterpretationEn: 'Infinite opportunities flow past. Take only yours. One ladle is enough.' },
  { id: 35, category: 'anxiety', quote: '此地无银三百两。', quoteEn: 'The sign reads "no silver buried here"—revealing exactly what it hides.', source: '寓言', zenInterpretation: '那些所谓的"内幕"和"必涨信号"，大多是诱你入局的饵。', zenInterpretationEn: 'The louder someone proclaims certainty, the more they reveal their deception.' },
  { id: 36, category: 'anxiety', quote: '静观其变。', quoteEn: 'Watch in stillness as things transform.', source: '兵法', zenInterpretation: '迷雾中开火，只会暴露自己的位置。等风来，等雾散。', zenInterpretationEn: 'Acting in fog only reveals your position. Wait for the wind. Wait for clarity.' },
  { id: 37, category: 'anxiety', quote: '宁静致远。', quoteEn: 'In tranquility, one reaches far.', source: '诸葛亮', zenInterpretation: '只有心沉下去，你才能看到那些藏在波形底下的长线趋势。', zenInterpretationEn: 'Only a settled mind can perceive what lies beneath the surface.' },
  { id: 38, category: 'anxiety', quote: '坐看云起时。', quoteEn: 'Sit and watch the clouds arise.', source: '王维', zenInterpretation: '波动就像云，无序且多变。坐下来看，别想去抓住它。', zenInterpretationEn: 'Waves are like clouds—formless, ever-changing. Sit and observe. Do not try to grasp them.' },
  { id: 39, category: 'anxiety', quote: '磨刀不误砍柴工。', quoteEn: 'Sharpening the blade does not delay the woodcutter\'s work.', source: '民谚', zenInterpretation: '那个不看盘、只看书的下午，可能让你少亏一个月的钱。', zenInterpretationEn: 'An afternoon spent sharpening your mind may save you a month of wounds.' },
  { id: 40, category: 'anxiety', quote: '千经万典，不如守一。', quoteEn: 'A thousand scriptures cannot match devotion to one.', source: '禅语', zenInterpretation: '搞一万个技术指标，不如守住你最擅长的那一招。', zenInterpretationEn: 'Master one stroke rather than dabble in ten thousand.' },
  { id: 41, category: 'anxiety', quote: '见龙在田，利见大人。', quoteEn: 'The dragon appears in the field. It is favorable to see the great one.', source: '《易经》', zenInterpretation: '机会冒头时，要果断。但在那之前，请老老实实待着。', zenInterpretationEn: 'When the moment appears, act without hesitation. Until then, wait without restlessness.' },
  { id: 42, category: 'anxiety', quote: '知其白，守其黑。', quoteEn: 'Know the bright, yet keep to the dark.', source: '《道德经》', zenInterpretation: '看透了繁华的表象，守住那颗冷静孤独的心。', zenInterpretationEn: 'See through the glitter. Hold fast to the quiet solitude within.' },
  { id: 43, category: 'anxiety', quote: '疑人不用，疑单不入。', quoteEn: 'If you doubt the person, do not employ them. If you doubt the move, do not make it.', source: '俗语', zenInterpretation: '只要心里有一丝不确定，就合上电脑，去散步。', zenInterpretationEn: 'If there is even a whisper of doubt, close the screen. Go for a walk.' },
  { id: 44, category: 'anxiety', quote: '大智若愚，大巧若拙。', quoteEn: 'Great wisdom appears foolish. Great skill appears clumsy.', source: '《老子》', zenInterpretation: '看起来最傻的持股策略，有时才是最高级的进攻。', zenInterpretationEn: 'The approach that looks most foolish is sometimes the most refined.' },
  { id: 45, category: 'anxiety', quote: '临深履薄。', quoteEn: 'Approaching the abyss, treading on thin ice.', source: '《诗经》', zenInterpretation: '面对市场，要像走在薄冰上一样敬畏。', zenInterpretationEn: 'Walk as though on thin ice. That reverence is your truest shield.' },

  // === 维度四：提升"执行力与纪律" (46-60) ===
  { id: 46, category: 'discipline', quote: '兵无常势，水无常形。', quoteEn: 'Forces have no constant formation. Water has no constant shape.', source: '《孙子兵法》', zenInterpretation: '别指望一套逻辑吃到老。市场变了，你的执念也要跟着变。', zenInterpretationEn: 'No single form endures forever. When the current shifts, shift with it—or be swept away.' },
  { id: 47, category: 'discipline', quote: '其疾如风，其徐如林。', quoteEn: 'Swift as the wind. Steady as the forest.', source: '《孙子兵法》', zenInterpretation: '进场要像风一样快，观望要像林一样静。别搞反了。', zenInterpretationEn: 'Enter like the wind—swift and decisive. Wait like the forest—still and patient. Never reverse these.' },
  { id: 48, category: 'discipline', quote: '指月之指，非月也。', quoteEn: 'The finger pointing at the moon is not the moon.', source: '《楞严经》', zenInterpretation: '技术指标只是指着月亮的手指。看月亮，别盯着手指看。', zenInterpretationEn: 'The indicator points toward truth but is not the truth itself. Look where it points, not at the finger.' },
  { id: 49, category: 'discipline', quote: '知行合一，致良知。', quoteEn: 'Unite knowing and doing. Reach the innate conscience.', source: '王阳明', zenInterpretation: '你明明知道该止损却动不了手？那是你还没真正"知道"。', zenInterpretationEn: 'If you know what to do yet cannot act, you do not truly know. Real knowing is doing.' },
  { id: 50, category: 'discipline', quote: '磨砖成镜，无有是处。', quoteEn: 'Polishing a brick will never make a mirror.', source: '禅宗公案', zenInterpretation: '每天死盯着盘面并不能让你变成大师。方向错了，越勤奋越危险。', zenInterpretationEn: 'Effort in the wrong direction is not diligence—it is blindness wearing the mask of discipline.' },
  { id: 51, category: 'discipline', quote: '言必信，行必果。', quoteEn: 'Words must be trustworthy. Actions must bear fruit.', source: '《论语》', zenInterpretation: '计划里说亏5%就走，到了那个点，手不要抖。', zenInterpretationEn: 'Honor the line you drew. When the moment arrives, let your hand be steady.' },
  { id: 52, category: 'discipline', quote: '圣人无常心。', quoteEn: 'The sage has no fixed mind.', source: '《老子》', zenInterpretation: '别对你的观点有感情。市场否定你时，立刻转弯。', zenInterpretationEn: 'Do not fall in love with your own opinions. When reality speaks, listen—and turn.' },
  { id: 53, category: 'discipline', quote: '庖丁解牛，目无全牛。', quoteEn: 'The master butcher no longer sees the whole ox—only its seams.', source: '《庄子》', zenInterpretation: '熟练到极致后，你看到的不是价格，而是结构的缝隙。', zenInterpretationEn: 'At the height of mastery, you no longer see the surface—only the spaces between.' },
  { id: 54, category: 'discipline', quote: '快刀斩乱麻。', quoteEn: 'A sharp blade cuts through tangled threads.', source: '民谚', zenInterpretation: '烂单子就是乱麻。越纠结缠得越紧。斩。', zenInterpretationEn: 'A tangled thread only tightens with hesitation. Cut.' },
  { id: 55, category: 'discipline', quote: '不迁怒，不贰过。', quoteEn: 'Do not transfer anger. Do not repeat mistakes.', source: '《论语》', zenInterpretation: '别怪机构，别怪政策。同样的坑，不要跳进去第二次。', zenInterpretationEn: 'Blame nothing. The only error worth fearing is the one you make twice.' },

  // === 维度五：实现"收盘归零" (61-75) ===
  { id: 61, category: 'reset', quote: '结庐在人境，而无车马喧。', quoteEn: 'I built my hut among the living, yet hear no clamor of carriage or horse.', source: '陶渊明', zenInterpretation: '关掉电脑，让华尔街的嘈杂留在门外。这里只有墨香。', zenInterpretationEn: 'Close the screen. Leave the noise outside. Here, there is only ink and silence.' },
  { id: 62, category: 'reset', quote: '万事随缘，随遇而安。', quoteEn: 'Let all things follow their nature. Be at peace wherever you land.', source: '处世哲学', zenInterpretation: '今天的得失已成定局。与其纠结，不如睡个好觉迎接明天。', zenInterpretationEn: 'What is done is done. Release it. Sleep well, and meet tomorrow with clear eyes.' },
  { id: 63, category: 'reset', quote: '凡所有相，皆是虚妄。', quoteEn: 'All that has form is illusion.', source: '《金刚经》', zenInterpretation: '闭上眼，想象那些曲线正在消失。剩下的，才是真实的你。', zenInterpretationEn: 'Close your eyes. Watch the curves dissolve. What remains—that is the real you.' },
  { id: 64, category: 'reset', quote: '宠辱不惊，闲看庭前花开落。', quoteEn: 'Unmoved by favor or disgrace, I watch the courtyard flowers bloom and fall.', source: '《菜根谭》', zenInterpretation: '盈也罢，亏也罢，不过是账户里的潮起潮落。', zenInterpretationEn: 'Gain or loss—merely tides rising and falling. The shore does not move.' },
  { id: 65, category: 'reset', quote: '归家稳坐，莫问前程。', quoteEn: 'Return home, sit in peace. Ask not what lies ahead.', source: '禅宗语录', zenInterpretation: '收盘了。回到你的本心，那才是最稳的底仓。', zenInterpretationEn: 'The day is done. Return to your center—that is the only foundation that does not shake.' },
  { id: 66, category: 'reset', quote: '空杯心态。', quoteEn: 'The empty cup.', source: '禅宗故事', zenInterpretation: '晚饭前，把心里的数字倒空。不然怎么装得下明天的机会？', zenInterpretationEn: 'Before evening falls, pour out the numbers. How else will you hold tomorrow?' },
  { id: 67, category: 'reset', quote: '万里无云万里天。', quoteEn: 'Ten thousand miles without a cloud—ten thousand miles of sky.', source: '禅诗', zenInterpretation: '让心境像收盘后的天空。云散了，蓝天一直都在。', zenInterpretationEn: 'Let your mind become the sky after the clouds have passed. The blue was always there.' },
  { id: 68, category: 'reset', quote: '独钓寒江雪。', quoteEn: 'Alone, fishing in the cold river snow.', source: '柳宗元', zenInterpretation: '喧嚣过后，守住这份孤独。孤独是交易员的护城河。', zenInterpretationEn: 'After the noise fades, guard this solitude. It is your deepest moat.' },
  { id: 69, category: 'reset', quote: '采菊东篱下。', quoteEn: 'Picking chrysanthemums by the eastern fence.', source: '陶渊明', zenInterpretation: '离开屏幕。去感受一朵花，去呼吸一阵风。', zenInterpretationEn: 'Leave the screen. Feel a flower. Breathe the wind. That is enough.' },
  { id: 70, category: 'reset', quote: '虚室生白。', quoteEn: 'In an empty room, light is born.', source: '《庄子》', zenInterpretation: '把脑子里的噪音清空，灵感自然会冒出来。', zenInterpretationEn: 'Empty the mind of noise, and clarity will arise on its own.' },

  // === 维度六：高阶"博弈与境界" (76-80) ===
  { id: 76, category: 'mastery', quote: '舍得舍得，不舍不得。', quoteEn: 'To let go is to gain. Without releasing, there is no receiving.', source: '民间哲学', zenInterpretation: '不敢舍弃小利的人，永远拿不住翻倍的大势。', zenInterpretationEn: 'Those who cannot release the small will never hold the great.' },
  { id: 77, category: 'mastery', quote: '弈棋落子，无悔。', quoteEn: 'Once the stone is placed on the board—no regret.', source: '棋经', zenInterpretation: '既然落笔交易，就承担后果。后悔是最高昂的心理成本。', zenInterpretationEn: 'Once you act, accept the consequence. Regret is the most expensive burden you can carry.' },
  { id: 78, category: 'mastery', quote: '夫唯不争，故天下莫能与之争。', quoteEn: 'Because he does not compete, no one in the world can compete with him.', source: '《老子》', zenInterpretation: '放弃一定要赢过谁的想法。你只要赢过昨天的那个贪婪的自己。', zenInterpretationEn: 'Stop trying to defeat others. Your only true opponent is who you were yesterday.' },
  { id: 79, category: 'mastery', quote: '众生畏果，菩萨畏因。', quoteEn: 'Ordinary beings fear consequences. The awakened fear causes.', source: '佛家格言', zenInterpretation: '庸才只在乎最后赚没赚钱，高手只在乎入场逻辑对不对。', zenInterpretationEn: 'The novice asks "did I win?" The master asks "was my reasoning sound?"' },
  { id: 80, category: 'mastery', quote: '无极而太极。', quoteEn: 'From the limitless arises the ultimate.', source: '《周易阐真》', zenInterpretation: '交易的终点是艺术，是哲学，是无求。', zenInterpretationEn: 'The final destination is not wealth. It is art. It is philosophy. It is wanting nothing.' },
];

/**
 * 根据 P&L 百分比获取对应类别
 */
export function getCategoryForPnl(pnl) {
  if (pnl > 5) return 'greed';
  if (pnl < -5) return 'fear';
  if (Math.abs(pnl) <= 5) return 'anxiety';
  return 'reset';
}

/**
 * 根据类别随机获取一条语料
 */
export function getRandomQuote(category) {
  const pool = corpus.filter(c => c.category === category);
  if (pool.length === 0) return corpus[0];
  return pool[Math.floor(Math.random() * pool.length)];
}

/**
 * 获取收盘归零语录
 */
export function getResetQuote() {
  return getRandomQuote('reset');
}
