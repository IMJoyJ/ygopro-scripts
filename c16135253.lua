--アギド
-- 效果：
-- 这张卡被战斗破坏送去墓地时，掷1次骰子。可以从自己的墓地中特殊召唤1只等级与掷出点数相同的天使族怪兽上场。（若掷出6，则包括6星以上的怪兽）。
function c16135253.initial_effect(c)
	-- 这张卡被战斗破坏送去墓地时，掷1次骰子。可以从自己的墓地中特殊召唤1只等级与掷出点数相同的天使族怪兽上场。（若掷出6，则包括6星以上的怪兽）。[脚本缺陷 YGO265] e1未声明CATEGORY_GRAVE_SPSUMMON且target未用SetOperationInfo标注LOCATION_GRAVE，会导致《屋敷童》《闭锁世界的冥神》等无法连锁
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(16135253,0))  --"掷骰子"
	e1:SetCategory(CATEGORY_DICE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(c16135253.condition)
	e1:SetTarget(c16135253.target)
	e1:SetOperation(c16135253.operation)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查这张卡被战斗破坏后当前是否位于墓地且破坏原因为战斗破坏
function c16135253.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsReason(REASON_BATTLE)
end
-- 过滤函数：筛选等级与骰子点数相同（掷出6时为6星以上）、种族为天使族且可以被此效果特殊召唤的怪兽
function c16135253.filter(c,e,tp,lv)
	if (lv~=6 and not c:IsLevel(lv) and c:IsLevelAbove(1)) or (lv==6 and c:IsLevelBelow(5)) then return false end
	return c:IsRace(RACE_FAIRY) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标函数：诱发必发效果故chk==0时直接返回true，并设置骰子效果的操作信息
function c16135253.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明本次效果包含投掷1次骰子的操作信息（注意：漏声明CATEGORY_SPECIAL_SUMMON与LOCATION_GRAVE，见第33行缺陷）
	Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
-- 效果处理函数：检查怪兽区空位后掷骰子，检索墓地符合条件的天使族怪兽，由玩家决定是否特殊召唤
function c16135253.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要怪兽区是否有空位，若无则直接结束处理（注：按卡文掷骰子本身不以空位为前提，此处在掷骰前直接返回属于边界偏差）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 由自己投掷1次骰子，结果存入变量dc（1~6）
	local dc=Duel.TossDice(tp,1)
	-- 从自己墓地中筛选受王家长眠之谷限制保护后仍满足filter条件（对应点数等级的天使族怪兽）的卡片组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c16135253.filter),tp,LOCATION_GRAVE,0,nil,e,tp,dc)
	-- 若墓地存在可特招的符合条件怪兽，则询问玩家是否要发动特殊召唤
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(16135253,1)) then  --"是否要特殊召唤天使族怪兽？"
		-- 向玩家发送“请选择要特殊召唤的卡”的选择提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选出的天使族怪兽表侧表示特殊召唤到自己场上。[真实脚本缺陷 YGO265] 本效果包含非取对象从墓地特殊召唤怪兽，但e1:SetCategory缺少CATEGORY_GRAVE_SPSUMMON且target缺少Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)，会导致《屋敷童》《闭锁世界的冥神》等检测墓地特招的效果无法正确连锁（参考官方FAQ fid=23215规则）；正确思路是在SetCategory补充+CATEGORY_GRAVE_SPSUMMON并在target中补上对应SetOperationInfo
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
