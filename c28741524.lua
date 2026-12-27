--念動収集機
-- 效果：
-- 自己墓地存在的2星以下的念动力族怪兽任意数量特殊召唤。那之后，自己受到这个效果特殊召唤的怪兽等级合计×300的数值的伤害。
function c28741524.initial_effect(c)
	-- 自己墓地存在的2星以下的念动力族怪兽任意数量特殊召唤。那之后，自己受到这个效果特殊召唤的怪兽等级合计×300的数值的伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c28741524.sptg)
	e1:SetOperation(c28741524.spop)
	c:RegisterEffect(e1)
end
-- 定义墓地过滤条件：检查是否为等级2以下、念动力族，且能被本效果特殊召唤的怪兽。
function c28741524.filter(c,e,tp)
	return c:IsLevelBelow(2) and c:IsRace(RACE_PSYCHO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义处理时过滤条件：检查对象卡是否仍与本效果有关联且为念动力族怪兽。
function c28741524.opfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsRace(RACE_PSYCHO)
end
-- 目标函数：在 chkc 分支校验已选对象是否为自己墓地的合法目标，在 chk==0 分支确认发动条件。
function c28741524.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c28741524.filter(chkc,e,tp) end
	-- 发动条件校验（chk==0）：确认自己怪兽区至少有1个空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续发动条件校验：确认自己墓地至少存在1只满足 filter 的可特殊召唤怪兽可作为对象。
		and Duel.IsExistingTarget(c28741524.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 获取自己当前怪兽区的可用空格数 ft，作为最多能选择的对象数量上限。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向发动玩家发送提示信息：提示「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从自己墓地选择1至 ft 只满足 filter 的怪兽，并设为本连锁的对象。
	local g=Duel.SelectTarget(tp,c28741524.filter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	-- 设置操作信息：宣告本连锁将特殊召唤已选的对象卡片组 g，数量为 g 中卡数。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
	local lv=g:GetSum(Card.GetLevel)
	-- 设置操作信息：宣告本连锁将对发动玩家 tp 造成 lv×300 的效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,lv*300)
end
-- 效果处理函数：筛选仍与本效果关联且为念动力族的对象怪兽；若空格数不足或受【青眼精灵龙】(59822133)影响且数量超过1只则不处理；否则同时特殊召唤它们，按实际特召成功怪兽的等级合计×300 对自己造成效果伤害。
function c28741524.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象中获取所有卡，并按 opfilter 过滤出仍与本效果关联且为念动力族的怪兽组 g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c28741524.opfilter,nil,e)
	-- 重新获取处理时自己怪兽区的可用空格数 ft，以应对连锁中格子被占用的情况。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft<g:GetCount() or (g:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)) then return end
	if g:GetCount()>0 then
		-- 将过滤后的怪兽组 g 以表侧表示同时特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		-- 获取刚才 Duel.SpecialSummon 实际成功特殊召唤的怪兽组 og，以便只计算实际出场怪兽的等级。
		local og=Duel.GetOperatedGroup()
		local lv=og:GetSum(Card.GetLevel)
		-- 插入中断效果 Duel.BreakEffect()，使特殊召唤与之后的伤害处理视为不同时进行（对应卡文「那之后」）。
		Duel.BreakEffect()
		-- 【真实脚本缺陷 / YGO402】效果处理中必然执行 Duel.Damage(tp,lv*300,REASON_EFFECT)，且 sptg 第 32 行也设置了 CATEGORY_DAMAGE 的 OperationInfo，但 e1 第 7 行仅写了 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)，漏掉了 +CATEGORY_DAMAGE。这会导致依赖 effect:IsHasCategory(CATEGORY_DAMAGE) 的反制效果判定或 AI 识别遗漏伤害属性。应将 e1:SetCategory 改为 CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE。
		Duel.Damage(tp,lv*300,REASON_EFFECT)
	end
end
