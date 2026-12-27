--WAKE CUP！ マキ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡和手卡1只反转怪兽给对方观看才能发动。那2只里侧守备表示特殊召唤。
-- ②：这张卡反转的场合，以场上1只里侧守备表示怪兽为对象发动。那只怪兽变成表侧攻击表示。
-- ③：自己结束阶段，以场上1张里侧表示卡为对象才能发动。那张卡送去墓地。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手牌里侧特召起动效果、②反转效果与③自己结束阶段送墓效果
function s.initial_effect(c)
	-- ①：把手卡的这张卡和手卡1只反转怪兽给对方观看才能发动。那2只里侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡反转的场合，以场上1只里侧守备表示怪兽为对象发动。那只怪兽变成表侧攻击表示。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"表示形式变更"
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)
	-- ③：自己结束阶段，以场上1张里侧表示卡为对象才能发动。那张卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"送去墓地"
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.tgcon)
	e3:SetTarget(s.tgtg)
	e3:SetOperation(s.tgop)
	c:RegisterEffect(e3)
end
-- ①效果代价过滤：手卡中未公开的反转怪兽，且能以里侧守备表示特殊召唤
function s.costfilter(c,e,tp)
	return c:IsType(TYPE_FLIP) and not c:IsPublic() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- ①效果代价函数：从手卡另选1只未公开的反转怪兽给对方确认并洗切手牌，建立效果联系并记录两张卡的观看提示标记
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 代价条件检查：确认手卡除自身外至少有1只符合s.costfilter条件的反转怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c,e,tp) end
	-- 向己方玩家发送选择给对方确认的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从手卡除自身外选择1只反转怪兽作为要展示的卡
	local sc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,c,e,tp):GetFirst()
	-- 将所选的反转怪兽向对方玩家展示确认
	Duel.ConfirmCards(1-tp,sc)
	-- 洗切己方手牌（注意：洗牌后对方不再知道手牌位置，导致后续里侧特召时需再次确认）
	Duel.ShuffleHand(tp)
	sc:CreateEffectRelation(e)
	e:SetLabelObject(sc)
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"因「睡醒一杯！玛奇朵咖啡」的效果被观看"
	sc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"因「睡醒一杯！玛奇朵咖啡」的效果被观看"
end
-- ①效果的target函数：检查【青眼精灵龙】(59822133)是否生效、自身能否里侧守备特召、怪兽区是否有至少2格空位及自身未公开
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 检查自己主要怪兽区是否有超过1个（至少2个）可用空格
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and not e:GetHandler():IsPublic() end
	-- 设置操作信息：预计从手卡特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND)
end
-- ①效果操作：校验两张卡均仍与连锁保持联系、无同时特召限制、有2格空位且均可里侧特召后将其里侧守备表示特殊召唤；注意缺少特殊召唤后的公开确认
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sc=e:GetLabelObject()
	local g=Group.FromCards(c,sc)
	local fg=g:Filter(Card.IsRelateToChain,nil)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 若自己主要怪兽区可用空格不足2个则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) or not sc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) then return end
	if fg:GetCount()~=2 then return end
	-- 【真实脚本缺陷 / YGO350】以 POS_FACEDOWN_DEFENSE 里侧守备表示特殊召唤2只怪兽到己方场上，但未在特殊召唤后调用 Duel.ConfirmCards(1-tp, fg) 向对方确认。由于 s.spcost 中仅确认了 sc 且随后执行了 Duel.ShuffleHand(tp) 洗切手牌，对方无法确认实际里侧特召到场上的这2只怪兽是否正是之前展示的卡（且规则要求里侧特召带特定条件怪兽时须向对方公开确认）。应在 Duel.SpecialSummon 后补充 Duel.ConfirmCards(1-tp, fg)
	Duel.SpecialSummon(fg,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- ②效果对象过滤：里侧守备表示的怪兽
function s.posfilter(c)
	return c:IsPosition(POS_FACEDOWN_DEFENSE)
end
-- ②效果的target函数（强制反转效果）：选择双方场上1只里侧守备表示怪兽作为对象并设置操作信息
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.posfilter(chkc) end
	if chk==0 then return true end
	-- 向己方玩家发送选择要改变表示形式的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让玩家从双方场上选择1只里侧守备表示怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计改变所选对象怪兽的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- ②效果操作：将仍与连锁保持联系且仍为里侧表示的对象怪兽变为表侧攻击表示
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToChain() and tc:IsFacedown() then
		-- 将对象怪兽的表示形式变为表侧攻击表示（会触发其反转效果）
		Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
	end
end
-- ③效果的发动条件：仅在自己的回合结束阶段满足
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为效果控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- ③效果对象过滤：里侧表示且可以送去墓地的卡
function s.tgfilter(c)
	return c:IsFacedown() and c:IsAbleToGrave()
end
-- ③效果的target函数：检查并选择双方场上1张里侧表示卡作为对象，设置送去墓地操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.tgfilter(chkc) end
	-- 发动条件检查：确认双方场上至少存在1张可送去墓地的里侧表示卡
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向己方玩家发送选择要送去墓地的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从双方场上选择1张里侧表示卡作为效果对象
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：预计将所选对象卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ③效果操作：将仍与连锁保持联系的对象卡以效果原因送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 将对象卡以效果原因送去墓地
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
