--D-HERO ダッシュガイ
-- 效果：
-- ①：1回合1次，把自己场上1只怪兽解放才能发动。这张卡的攻击力直到回合结束时上升1000。
-- ②：这张卡攻击的场合，战斗阶段结束时变成守备表示。
-- ③：只在这张卡在墓地存在才有1次，自己在自己抽卡阶段抽卡时，那卡是怪兽的场合，把那1只怪兽给双方确认才能发动。这张卡在墓地存在的场合，那只确认的怪兽特殊召唤。
function c81866673.initial_effect(c)
	-- ①：1回合1次，把自己场上1只其他怪兽解放才能发动。这张卡的攻击力直到回合结束时上升1000。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(81866673,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c81866673.atkcost)
	e1:SetOperation(c81866673.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡攻击的场合，战斗阶段结束时变成守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c81866673.poscon)
	e2:SetOperation(c81866673.posop)
	c:RegisterEffect(e2)
	-- ③：只在这张卡在墓地存在才有1次，自己在自己抽卡阶段把怪兽抽到时，把那之内的1只给双方确认才能发动。这张卡在墓地存在的场合，那只确认的怪兽特殊召唤。（以EFFECT_FLAG_NO_TURN_RESET配合SetCountLimit(1)实现墓地存在期间仅1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(81866673,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_NO_TURN_RESET)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1)
	e3:SetCode(EVENT_DRAW)
	e3:SetCondition(c81866673.spcon)
	e3:SetTarget(c81866673.sptg)
	e3:SetOperation(c81866673.spop)
	c:RegisterEffect(e3)
end
-- ①效果的发动代价函数：检查并选择解放自己场上除自身以外的1只怪兽
function c81866673.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在除自身以外至少1只可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,nil,1,e:GetHandler()) end
	-- 让自己从场上选择1只除自身以外的可解放怪兽
	local g=Duel.SelectReleaseGroup(tp,nil,1,1,e:GetHandler())
	-- 以代价原因解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- ①效果的处理函数：若自身仍表侧且与本效果有关联，则令自身攻击力直到回合结束时上升1000（注意内部e1存在YGO401缺陷，缺少RESET_DISABLE）
function c81866673.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 这张卡的攻击力直到回合结束时上升1000。（存在缺陷：SetReset缺少RESET_DISABLE，详见第49行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(1000)
	-- 【缺陷/YGO401，真缺陷】此为发动型效果改变自身攻击力（owner==handler），依据官方FAQ 18191及ocgcore/card.cpp，缺少RESET_DISABLE时在受到无限泡影/效果遮蒙者等临时无效期间不会被永久重置，无效解除后攻击力会错误回弹；应改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
-- ②效果的发动条件函数：检查自身本回合攻击次数是否大于0
function c81866673.poscon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetAttackedCount()>0
end
-- ②效果的处理函数：战斗阶段结束时若自身仍为攻击表示，则变为表侧守备表示
function c81866673.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsAttackPos() then
		-- 将自身变为表侧守备表示
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- ③效果的发动条件函数：确认是自己在自己的抽卡阶段抽卡
function c81866673.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定抽卡玩家为自己、当前为自己回合且处于抽卡阶段
	return ep==tp and Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_DRAW
end
-- ③效果的过滤函数：判定卡在手卡且可被特殊召唤
function c81866673.spfilter(c,e,tp)
	return c:IsLocation(LOCATION_HAND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：检查怪兽区空位与抽到的卡中是否存在可特殊召唤的怪兽，并将确认的那1只设为广义对象
function c81866673.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and eg:IsExists(c81866673.spfilter,1,nil,e,tp) end
	if eg:GetCount()==1 then
		-- 向对方确认抽到的这1张怪兽卡
		Duel.ConfirmCards(1-tp,eg)
		-- 洗切自己手卡以重置公开信息状态
		Duel.ShuffleHand(tp)
		-- 将确认的抽卡设为本连锁的广义对象
		Duel.SetTargetCard(eg)
		-- 设置特殊召唤操作信息，登记目标为抽到的那1张卡
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,eg,1,0,0)
	else
		-- 提示自己选择要特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local g=eg:FilterSelect(tp,c81866673.spfilter,1,1,nil,e,tp)
		-- 向对方确认所选的1只抽到的怪兽
		Duel.ConfirmCards(1-tp,g)
		-- 洗切自己手卡以重置公开信息状态
		Duel.ShuffleHand(tp)
		-- 将选中的怪兽设为本连锁的广义对象
		Duel.SetTargetCard(g)
		-- 设置特殊召唤操作信息，登记目标为选中的那1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	end
end
-- ③效果的处理函数：若自身仍在墓地且与效果有关联，则特殊召唤此前确认的目标怪兽
function c81866673.spop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	-- 获取连锁记录的广义对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以表侧表示特殊召唤该怪兽到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
