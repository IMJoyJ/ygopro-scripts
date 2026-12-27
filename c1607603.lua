--想定GUYS
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以从以下效果选择1个发动。
-- ●自己场上没有怪兽存在的场合才能发动。从卡组把1只战士族·4星怪兽特殊召唤。
-- ●以自己场上1只战士族怪兽为对象才能发动。把持有那只怪兽的等级以下的等级的1只战士族·地属性怪兽从自己的卡组·墓地特殊召唤。
local s,id,o=GetID()
-- 注册这张卡的发动效果e1（从两个选项中选择1个特殊召唤战士族怪兽），并设置1回合1次的誓约限制
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：可以从以下效果选择1个发动。●自己场上没有怪兽存在的场合才能发动。从卡组把1只战士族·4星怪兽特殊召唤。●以自己场上1只战士族怪兽为对象才能发动。把持有那只怪兽的等级以下的等级的1只战士族·地属性怪兽从自己的卡组·墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	-- 【真实脚本缺陷/YGO301】目标函数s.sptg在第二个选项分支中调用了Duel.SelectTarget取对象，但效果e1完全未调用SetProperty(EFFECT_FLAG_CARD_TARGET)（也未按选项动态设置Property）；这会导致引擎不将e1识别为取对象效果，影响与取对象抗性、转移或检测相关效果的交互，应在op==1分支中动态设置EFFECT_FLAG_CARD_TARGET并在op==0时清除（或在e1上正确管理该标志）
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- 第一个选项的过滤条件：等级4的战士族且可被特殊召唤的怪兽
function s.sdfilter(c,e,tp)
	return c:IsRace(RACE_WARRIOR) and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 第二个选项的对象怪兽过滤条件：自己场上表侧表示、有等级的战士族怪兽，且卡组·墓地存在可被特招的不超过其等级的战士族·地属性怪兽
function s.slfilter(c,e,tp)
	local lv=c:GetLevel()
	-- 检查怪兽为表侧表示战士族且等级大于0，并且自己卡组·墓地存在等级在其以下的可特招战士族·地属性怪兽
	return c:IsRace(RACE_WARRIOR) and c:IsFaceup() and lv>0 and Duel.IsExistingMatchingCard(s.lvfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,lv,e,tp)
end
-- 第二个选项的特殊召唤怪兽过滤条件：等级在目标怪兽等级以下的战士族·地属性且可被特殊召唤的怪兽
function s.lvfilter(c,lv,e,tp)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_WARRIOR) and c:IsLevelBelow(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动效果的目标函数：判断两个选项各自的发动条件，让玩家二选一并记录选项，随后设置操作信息或选择对象
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return e:GetLabel()==1 and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) end
	-- 检查选项1的前置条件：自己怪兽区域没有怪兽存在
	local b1 = not Duel.IsExistingMatchingCard(nil,tp,LOCATION_MZONE,0,1,nil)
		-- 继续检查选项1条件：自己怪兽区有空位且卡组存在符合条件的4星战士族怪兽
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sdfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	-- 检查选项2的前置条件：自己怪兽区域有空位
	local b2 = Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续检查选项2条件：自己场上存在可作为对象的符合条件战士族怪兽
		and Duel.IsExistingTarget(s.slfilter,tp,LOCATION_MZONE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	-- 让玩家从当前可用的选项中选择1个发动
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,0),0},  --"卡组把1只战士族·4星怪兽特殊召唤"
		{b2,aux.Stringid(id,1),1})  --"以自己场上1只战士族怪兽为对象，特殊召唤"
	e:SetLabel(op)
	if op==0 then
		-- 选项1：设置操作信息为从自己卡组特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	else
		-- 向自己发送选择效果对象的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		-- 选项2：选择自己场上1只符合条件的战士族怪兽作为效果对象
		Duel.SelectTarget(tp,s.slfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
		-- 选项2：设置操作信息为从自己卡组·墓地特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	end
end
-- 发动效果的处理函数：根据所选分支从卡组或卡组·墓地特殊召唤1只符合条件的怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否仍有空位，没有则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local op = e:GetLabel()
	local g
	-- 向自己发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	if op==0 then
		-- 选项1：从自己卡组选择1只4星战士族怪兽
		g = Duel.SelectMatchingCard(tp,s.sdfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	else
		-- 选项2：获取发动时选择的自己场上那只战士族对象怪兽
		local tc = Duel.GetFirstTarget()
		if not tc:IsRelateToEffect(e) or tc:IsFacedown() or not tc:IsType(TYPE_MONSTER) then return end
		-- 选项2：受王家长眠之谷效果限制，从自己卡组·墓地选择1只等级不超过对象怪兽的战士族·地属性怪兽
		g = Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.lvfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tc:GetLevel(),e,tp)
	end
	if g and g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
