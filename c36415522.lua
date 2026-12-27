--EMピンチヘルパー
-- 效果：
-- ①：1回合1次，对方怪兽的直接攻击宣言时才能把这个效果发动。那次攻击无效，从卡组把1只「娱乐伙伴」怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
-- ②：自己怪兽和对方怪兽进行战斗的攻击宣言时，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。那次战斗发生的对自己的战斗伤害变成0。
function c36415522.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，对方怪兽的直接攻击宣言时才能把这个效果发动。那次攻击无效，从卡组把1只「娱乐伙伴」怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c36415522.spcon)
	e2:SetTarget(c36415522.sptg)
	e2:SetOperation(c36415522.spop)
	c:RegisterEffect(e2)
	-- ②：自己怪兽和对方怪兽进行战斗的攻击宣言时，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。那次战斗发生的对自己的战斗伤害变成0。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(c36415522.atkcost)
	e3:SetTarget(c36415522.atktg)
	e3:SetOperation(c36415522.atkop)
	c:RegisterEffect(e3)
end
-- ①效果的特召过滤条件：卡组中可特殊召唤的「娱乐伙伴」怪兽
function c36415522.filter(c,e,tp)
	return c:IsSetCard(0x9f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动条件：对方怪兽进行直接攻击宣言
function c36415522.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击怪兽属于对方且没有攻击对象（即为直接攻击）
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- ①效果的target函数：检查己方怪兽区域空位及卡组中是否有可特殊召唤的「娱乐伙伴」怪兽
function c36415522.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：己方主要怪兽区域是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在至少1只可特殊召唤的「娱乐伙伴」怪兽
		and Duel.IsExistingMatchingCard(c36415522.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记操作信息：从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的operation函数：无效该次攻击，并从卡组特殊召唤1只「娱乐伙伴」怪兽且使其效果无效
function c36415522.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 尝试无效当前攻击，若未能成功无效则终止处理
	if not Duel.NegateAttack() then return end
	-- 若处理时己方怪兽区域没有可用空格，则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组选择1只可特殊召唤的「娱乐伙伴」怪兽
	local g=Duel.SelectMatchingCard(tp,c36415522.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若选出怪兽且以表侧表示分步特殊召唤成功，则继续为其施加效果无效状态
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽的效果无效化。（施加怪兽效果无效 EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化。（施加效果无效 EFFECT_DISABLE_EFFECT）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤的收尾处理
	Duel.SpecialSummonComplete()
end
-- ②效果的cost函数：检查本卡已就绪且表侧表示可作为代价送墓，然后将其送去墓地
function c36415522.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsStatus(STATUS_EFFECT_ENABLED) and c:IsAbleToGraveAsCost() end
	-- 以支付代价原因将魔法与陷阱区域的本卡送去墓地
	Duel.SendtoGrave(c,REASON_COST)
end
-- ②效果的target函数：检查为己方怪兽与对方怪兽之间的战斗并记录己方战斗怪兽
function c36415522.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取本次攻击的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次攻击的被攻击怪兽
	local d=Duel.GetAttackTarget()
	if chk==0 then return d and a:GetControler()~=d:GetControler() end
	if a:IsControler(1-tp) then a=d end
	e:SetLabelObject(a)
end
-- ②效果的operation函数：若记录的己方怪兽仍与战斗相关，则注册全局效果使该战斗对己方的战斗伤害变为0
function c36415522.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() then
		-- 那次战斗发生的对自己的战斗伤害变成0。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetValue(1)
		e1:SetCondition(c36415522.damcon)
		-- [真缺陷/YGO334] 在攻击宣言时（EVENT_ATTACK_ANNOUNCE）回调中为 e1 设置了裸 RESET_PHASE+PHASE_DAMAGE_CAL 重置；ocgcore 仅在进入并结束 PHASE_DAMAGE_CAL 时触发重置，若本次攻击被无效、发生回卷或怪兽离场未进入伤害计算，该效果将永久泄漏（建议补充 +PHASE_DAMAGE 或 +PHASE_END，如 RESET_PHASE+PHASE_DAMAGE_CAL+PHASE_END）
		e1:SetReset(RESET_PHASE+PHASE_DAMAGE_CAL)
		e1:SetLabelObject(tc)
		-- 将免除战斗伤害的全局玩家效果注册到己方玩家上
		Duel.RegisterEffect(e1,tp)
	end
end
-- ②效果的免伤适用条件：当前正在进行战斗的双方怪兽之一为先前记录的己方怪兽
function c36415522.damcon(e)
	local tc=e:GetLabelObject()
	-- 检查先前记录的己方怪兽是否为当前战斗的攻击怪兽或被攻击怪兽
	return tc==Duel.GetAttacker() or tc==Duel.GetAttackTarget()
end
