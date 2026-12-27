--フォーム・チェンジ
-- 效果：
-- ①：以自己场上1只「英雄」融合怪兽为对象才能发动。那只怪兽回到额外卡组，和那只怪兽的原本等级相同等级而卡名不同的1只「假面英雄」怪兽当作「假面变化」的特殊召唤从额外卡组特殊召唤。
function c84536654.initial_effect(c)
	-- ①：以自己场上1只「英雄」融合怪兽为对象才能发动。那只怪兽回到额外卡组，和那只怪兽的原本等级相同等级而卡名不同的1只「假面英雄」怪兽当作「假面变化」的特殊召唤从额外卡组特殊召唤。【脚本缺陷/YGO402】：e1:SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TODECK；虽然 target 中设置了 SetOperationInfo(0,CATEGORY_TODECK,...)，但 activate 实际调用了 Duel.SendtoDeck，缺失 CATEGORY_TODECK 会导致仅检查效果 Category 的判定（如部分效果检测或 AI）漏判，应补为 e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c84536654.target)
	e1:SetOperation(c84536654.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选额外卡组中等级等于 lv、属于「假面英雄」(0xa008)字段、卡名不等于 code、能当作「假面变化」特殊召唤（无视苏生限制）且有可用额外怪兽区格子的怪兽。
function c84536654.spfilter(c,code,lv,e,tp,mc)
	return c:IsLevel(lv) and c:IsSetCard(0xa008) and not c:IsCode(code) and c:IsCanBeSpecialSummoned(e,SUMMON_VALUE_MASK_CHANGE,tp,false,true)
		-- 检查若让目标怪兽 mc 离场后，我方场上是否仍有可将额外怪兽 c 特殊召唤的可用格子（防连接箭头/格子限制死锁）。
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 过滤函数：筛选自己场上表侧表示、属于「英雄」(0x8)字段的融合怪兽，须能返回额外卡组，且额外卡组中存在至少1只符合 spfilter 条件的可特殊召唤怪兽。
function c84536654.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x8) and c:IsType(TYPE_FUSION) and c:IsAbleToExtra()
		-- 检查额外卡组是否存在与当前「英雄」融合怪兽卡名不同、原本等级相同的「假面英雄」怪兽，并传入自身 c 作为即将离场的占位怪兽来计算可用格子。
		and Duel.IsExistingMatchingCard(c84536654.spfilter,tp,LOCATION_EXTRA,0,1,nil,c:GetCode(),c:GetOriginalLevel(),e,tp,c)
end
-- 发动时的对象检查与信息登记函数：验证场上存在符合条件的「英雄」融合怪兽，让玩家选择1只作为对象并登记回额外与特召操作信息。
function c84536654.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c84536654.filter(chkc,e,tp) end
	-- 发动合法性检查：确认自己怪兽区域是否存在至少1只满足 filter 条件的「英雄」融合怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c84536654.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向发动玩家发送提示信息，要求选择要返回卡组（额外卡组）的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己怪兽区域选择1只满足 filter 条件的「英雄」融合怪兽并设置为本连锁的对象。
	local g=Duel.SelectTarget(tp,c84536654.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 登记本连锁的操作信息：将选中的对象卡 g（1张）返回卡组/额外卡组（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	-- 登记本连锁的操作信息：将从额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：确认对象仍与本效果有联系后，先记录其卡名与原本等级，将其送回额外卡组，再从额外卡组选择符合条件的「假面英雄」当作「假面变化」特殊召唤并完成正规召唤手续。
function c84536654.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的连锁对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local code=tc:GetCode()
	local lv=tc:GetOriginalLevel()
	-- 将对象怪兽以效果原因送回额外卡组（融合怪兽使用 SEQ_DECKTOP 仍会回到额外卡组），若未能成功返回则中止后续处理。【脚本缺陷/YGO402】：此处实际执行了 Duel.SendtoDeck，但所属效果 e1 的 SetCategory 未包含 CATEGORY_TODECK，应在 initial_effect 中补充 CATEGORY_TODECK。
	if Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)==0 then return end
	-- 向发动玩家发送提示信息，要求选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足 spfilter 条件（等级与原本等级相同、卡名不同、「假面英雄」字段且有可用格子）的怪兽，因对象已离场故 mc 传 nil。
	local g=Duel.SelectMatchingCard(tp,c84536654.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,code,lv,e,tp,nil)
	if g:GetCount()>0 then
		-- 中断当前效果处理，使返回额外卡组与之后的特殊召唤视为不同时处理（会造成时点变化）。
		Duel.BreakEffect()
		-- 将选中的「假面英雄」怪兽当作「假面变化」的特殊召唤（SUMMON_VALUE_MASK_CHANGE）表侧表示特殊召唤到自己场上，不无视召唤条件但无视苏生限制。
		Duel.SpecialSummon(g,SUMMON_VALUE_MASK_CHANGE,tp,tp,false,true,POS_FACEUP)
		g:GetFirst():CompleteProcedure()
	end
end
