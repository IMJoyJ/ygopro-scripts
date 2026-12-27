--ワルキューレの抱擁
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「女武神」怪兽不能特殊召唤。
-- ①：自己场上的怪兽只有「女武神」怪兽的场合，以自己场上1只攻击表示的「女武神」怪兽和对方场上1只表侧表示怪兽为对象才能发动。那只自己怪兽变成守备表示，那只对方怪兽除外。
function c45584727.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「女武神」怪兽不能特殊召唤。①：自己场上的怪兽只有「女武神」怪兽的场合，以自己场上1只攻击表示的「女武神」怪兽和对方场上1只表侧表示怪兽为对象才能发动。那只自己怪兽变成守备表示，那只对方怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,45584727+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c45584727.rmcost)
	e1:SetCondition(c45584727.rmcon)
	e1:SetTarget(c45584727.rmtg)
	e1:SetOperation(c45584727.rmop)
	c:RegisterEffect(e1)
	-- 【轻微裁定偏差/YGO346】注册特殊召唤自定义行动计数器：以 c45584727.counterfilter 检查本回合已进行的特殊召唤是否仅包含「女武神」怪兽。但 counterfilter 缺少 c:IsFaceup() 校验；按 OCG 裁定里侧特召的怪兽在场上不具备公开字段，可能漏记违规的里侧特殊召唤，建议补充 c:IsFaceup() 判定。
	Duel.AddCustomActivityCounter(45584727,ACTIVITY_SPSUMMON,c45584727.counterfilter)
end
-- 定义特殊召唤计数器的过滤函数：判断怪兽是否属于「女武神」(0x122)字段（【注意/YGO346】未校验 c:IsFaceup()，若此前以里侧守备表示特召「女武神」怪兽可能被误判为合法）
function c45584727.counterfilter(c)
	return c:IsSetCard(0x122)
end
-- 定义发动代价函数：检查本回合未特召过非「女武神」怪兽，并施加本回合只能特召「女武神」怪兽的誓约限制
function c45584727.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认本回合特殊召唤计数器为0（即尚未违规特殊召唤过）
	if chk==0 then return Duel.GetCustomActivityCount(45584727,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是「女武神」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c45584727.splimit)
	-- 向己方注册本回合持续生效的特殊召唤限制誓约效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义特召限制过滤函数：禁止特殊召唤不属于「女武神」(0x122)字段的怪兽
function c45584727.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x122)
end
-- 定义发动条件辅助过滤函数1：检查怪兽是否属于「女武神」(0x122)字段（注：此处未写 IsFaceup()，但因 rmcon 同时以 cfilter2 排除了所有里侧怪兽，实际判定不会误放行）
function c45584727.cfilter(c)
	return c:IsSetCard(0x122)
end
-- 定义发动条件辅助过滤函数2：匹配里侧表示或不属于「女武神」(0x122)字段的怪兽（用于否定检查）
function c45584727.cfilter2(c)
	return c:IsFacedown() or not c:IsSetCard(0x122)
end
-- 定义①效果的发动条件函数：自己怪兽区至少有1只「女武神」怪兽，且不存在里侧表示或非「女武神」怪兽
function c45584727.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区至少存在1只「女武神」怪兽
	return Duel.IsExistingMatchingCard(c45584727.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 并确认自己怪兽区不存在里侧表示怪兽或非「女武神」怪兽
		and not Duel.IsExistingMatchingCard(c45584727.cfilter2,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义①效果的己方对象过滤函数：表侧攻击表示的「女武神」怪兽
function c45584727.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x122) and c:IsPosition(POS_FACEUP_ATTACK)
end
-- 定义①效果的对方对象过滤函数：表侧表示且可被除外的怪兽
function c45584727.rmfilter(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- 定义①效果的发动检查与取对象函数：不允许转对象（chkc返回false），检查双方怪兽区是否各存在1只合法目标
function c45584727.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查发动合法性（chk==0）：确认自己怪兽区存在至少1只表侧攻击表示的「女武神」怪兽可成为对象
	if chk==0 then return Duel.IsExistingTarget(c45584727.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 并确认对方怪兽区存在至少1只表侧表示且可除外的怪兽可成为对象
		and Duel.IsExistingTarget(c45584727.rmfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向己方发送选择提示：请选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 从自己怪兽区选择1只满足 tgfilter 的攻击表示「女武神」怪兽作为对象
	local g1=Duel.SelectTarget(tp,c45584727.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向己方发送选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从对方怪兽区选择1只满足 rmfilter 的表侧表示怪兽作为对象
	local g2=Duel.SelectTarget(tp,c45584727.rmfilter,tp,0,LOCATION_MZONE,1,1,nil)
	e:SetLabelObject(g2:GetFirst())
	-- 设置改变己方对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g1,1,0,0)
	-- 设置除外对方对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g2,1,0,0)
end
-- 定义①效果的处理函数：先将己方攻击表示的「女武神」怪兽变成表侧守备表示，成功后将对方对象怪兽表侧除外
function c45584727.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local hc=e:GetLabelObject()
	-- 获取本次连锁的所有对象卡（己方与对方怪兽各1只）
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	if tc==hc then tc=g:GetNext() end
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e)
		-- 若己方对象成功从表侧攻击表示变为表侧守备表示，且对方对象仍与效果保持联系
		and Duel.ChangePosition(tc,POS_FACEUP_DEFENSE)>0 and hc:IsRelateToEffect(e) then
		-- 将对方对象怪兽以表侧表示除外
		Duel.Remove(hc,POS_FACEUP,REASON_EFFECT)
	end
end
