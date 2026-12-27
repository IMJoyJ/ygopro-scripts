--ドリル・ウォリアー
-- 效果：
-- 「钻头同调士」＋调整以外的怪兽1只以上
-- 1回合1次，自己的主要阶段时才能发动。这张卡的攻击力变成一半，这个回合这张卡可以直接攻击对方玩家。此外，1回合1次，自己的主要阶段时才能发动。丢弃1张手卡并把这张卡从游戏中除外。下次的自己的准备阶段时，这个效果除外的这张卡在自己场上特殊召唤。那之后，选自己墓地1只怪兽加入手卡。
function c3429238.initial_effect(c)
	-- 声明同调召唤素材卡名列表包含「钻头同调士」（56286179）
	aux.AddMaterialCodeList(c,56286179)
	-- 添加同调召唤手续：需要满足tfilter的调整怪兽1只，以及调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,c3429238.tfilter,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 1回合1次，自己的主要阶段时才能发动。这张卡的攻击力变成一半，这个回合这张卡可以直接攻击对方玩家。（注：真实脚本缺陷——datcon错加PHASE_MAIN1与aux.bpcon限制，与官方裁定不符；且e1攻击力减半缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3429238,0))  --"攻击力变成一半数值"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c3429238.datcon)
	e1:SetTarget(c3429238.dattg)
	e1:SetOperation(c3429238.datop)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，自己的主要阶段时才能发动。丢弃1张手卡并把这张卡从游戏中除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(3429238,1))  --"把这张卡从游戏中除外"
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_HANDES_SELF)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c3429238.rmtg)
	e2:SetOperation(c3429238.rmop)
	c:RegisterEffect(e2)
	-- 下次的自己的准备阶段时，这个效果除外的这张卡在自己场上特殊召唤。那之后，选自己墓地1只怪兽加入手卡。（注：真实脚本缺陷——e3的SetCategory漏了CATEGORY_TOHAND）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(3429238,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_REMOVED)
	e3:SetCondition(c3429238.spcon)
	e3:SetTarget(c3429238.sptg)
	e3:SetOperation(c3429238.spop)
	c:RegisterEffect(e3)
end
c3429238.material_setcode=0x1017
-- 定义同调调整素材过滤条件：卡名为「钻头同调士」或带有代替指定同调素材效果（20932152，如「速攻同调士」）的怪兽
function c3429238.tfilter(c)
	return c:IsCode(56286179) or c:IsHasEffect(20932152)
end
-- 定义e1的发动条件函数datcon，限制为自己主要阶段1且能够进入战斗阶段
function c3429238.datcon(e,tp,eg,ep,ev,re,r,rp)
	-- 真实脚本缺陷：官方基础裁定明确指出钻头战士的减半直击效果无论本回合能否进入战斗阶段、自身能否攻击都能发动；此处强行限定PHASE_MAIN1与aux.bpcon会导致不能进入战阶或主要阶段2时无法发动（应移除多余阶段/战阶限制）
	return Duel.GetCurrentPhase()==PHASE_MAIN1 and aux.bpcon(e,tp,eg,ep,ev,re,r,rp)
end
-- 定义e1的发动处理函数dattg：始终允许发动，并向对方提示玩家选择了该效果描述
function c3429238.dattg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向对方玩家提示我方选择发动了「攻击力变成一半数值」效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 定义e1的效果处理函数datop：若这张卡仍在场表侧且与效果有联系，则赋予攻击力减半（缺RESET_DISABLE）和本回合可直接攻击的效果
function c3429238.datop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力变成一半（注：真实脚本缺陷——第56行SetReset缺少+RESET_DISABLE，详见该行诊断注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(math.ceil(c:GetAttack()/2))
		-- [真实缺陷/YGO401] 仅作用于自身的发动型攻守变化效果未包含RESET_DISABLE；按官方OCG FAQ 18191，若被无限泡影/效果遮蒙者等临时无效，无效结束后攻击力会错误回弹到减半状态，应改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 这个回合这张卡可以直接攻击对方玩家。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- 定义e2的发动处理函数rmtg：检查手卡至少有1张且自身可被除外，提示对方并登记丢弃手卡与除外自身的操作信息
function c3429238.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查我方手卡数量大于0且这张卡可以除外
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 and e:GetHandler():IsAbleToRemove() end
	-- 向对方玩家提示我方选择发动了「把这张卡从游戏中除外」效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：自己玩家丢弃1张手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	-- 设置操作信息：将这张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
-- 定义e2的效果处理函数rmop：选择并丢弃1张手卡，成功后将自身表侧除外并注册标记以便下次自己准备阶段特召
function c3429238.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己玩家发送选择提示「请选择要丢弃的手牌」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
	-- 从自己手卡中选择1张卡准备丢弃
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的手卡送去墓地（丢弃）
		Duel.SendtoGrave(g,REASON_EFFECT+REASON_DISCARD)
		-- 若这张卡仍与效果有联系且成功将其表侧除外，则进入标记注册流程
		if c:IsRelateToEffect(e) and Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)~=0 then
			e:GetHandler():RegisterFlagEffect(3429238,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,0,1)
		end
	end
end
-- 定义e3的发动条件函数spcon：判定当前回合玩家是否为这张卡的控制者
function c3429238.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 仅在自己的回合时满足触发条件
	return Duel.GetTurnPlayer()==tp
end
-- 定义e3的发动处理函数sptg：检查是否存在e2除外时登记的标记，重置标记并登记特殊召唤自身的操作信息
function c3429238.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(3429238)~=0 end
	e:GetHandler():ResetFlagEffect(3429238)
	-- 设置操作信息：特殊召唤这张卡（注：此处未同时登记CATEGORY_TOHAND的模糊操作信息）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义墓地回收过滤条件filter：属于怪兽卡且可以加入手卡
function c3429238.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义e3的效果处理函数spop：先检测王家长眠之谷效果，再特殊召唤自身，成功后中断时点并选自己墓地1只怪兽加入手卡
function c3429238.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 预先获取自己墓地中所有满足条件可加入手卡的怪兽组tg
	local tg=Duel.GetMatchingGroup(c3429238.filter,tp,LOCATION_GRAVE,0,nil)
	-- 检测目标卡片组是否受到王家长眠之谷效果影响，若受影响且可无效则中止效果处理
	if aux.NecroValleyNegateCheck(tg) then return end
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 若将这张卡在自己场上表侧表示特殊召唤成功（数量不为0），则继续执行后续回收处理
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 中断当前效果处理，使后续「选墓地怪兽加入手卡」视为与特殊召唤不同时处理
		Duel.BreakEffect()
		-- 向自己玩家发送选择提示「请选择要加入手牌的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local g=tg:Select(tp,1,1,nil)
		if g:GetCount()>0 then
			-- [真实缺陷/YGO402] 将选中的墓地怪兽加入持有者手卡；但效果e3的SetCategory仅写了CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION，遗漏了CATEGORY_TOHAND，会导致针对「加入手卡效果」的连锁检测漏判，应在e3:SetCategory中补充+CATEGORY_TOHAND
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示加入手卡的怪兽卡
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
