--C・ドラゴン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 可以把自己墓地存在的名字带有「链」的怪兽全部从游戏中除外。这个效果每除外1只怪兽，这张卡的攻击力直到这个回合的结束阶段时上升200。每次这张卡给与对方基本分战斗伤害，从对方卡组上面把3张卡送去墓地。
function c19974580.initial_effect(c)
	-- 定义同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 效果①：可以把自己墓地存在的名字带有「链」的怪兽全部从游戏中除外。这个效果每除外1只怪兽，这张卡的攻击力直到这个回合的结束阶段时上升200。（【缺陷汇总】第12行e1:SetHintTiming(TIMING_DAMAGE_STEP)对起动效果无实际作用属冗余写法；第28行rfilter漏检IsType(TYPE_MONSTER)会误除外「链」魔法卡；第45行缺失RESET_DISABLE存在YGO401缺陷。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e1:SetDescription(aux.Stringid(19974580,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c19974580.attg)
	e1:SetOperation(c19974580.atop)
	c:RegisterEffect(e1)
	-- 效果②：每次这张卡给与对方基本分战斗伤害，从对方卡组上面把3张卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(19974580,1))  --"卡组上面3张卡送去墓地"
	e2:SetCategory(CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetCondition(c19974580.ddcon)
	e2:SetTarget(c19974580.ddtg)
	e2:SetOperation(c19974580.ddop)
	c:RegisterEffect(e2)
end
-- 过滤器：名字带有「链」（0x25）且可被除外的卡。【真缺陷】卡文要求除外「链」怪兽，但此处漏掉了c:IsType(TYPE_MONSTER)判定，若墓地存在属于「链」字段的魔法卡（如毒链、麻痹链等），会被错误发动/除外并计入攻击力提升！
function c19974580.rfilter(c)
	return c:IsSetCard(0x25) and c:IsAbleToRemove()
end
-- ①效果Target处理：检查我方墓地是否存在符合rfilter的卡（官方补充裁定确认除外属于效果处理而非代价），并登记全部待除外卡的操作信息。【缺陷】受rfilter漏检IsType(TYPE_MONSTER)影响，仅墓地有「链」魔法卡时也会误判可发动。
function c19974580.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查我方墓地是否存在至少1张满足rfilter的卡（注：因rfilter漏检怪兽类型，会误把「链」魔法卡当作合法对象）
	if chk==0 then return Duel.IsExistingMatchingCard(c19974580.rfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 获取我方墓地中所有满足rfilter的「链」卡组（注：会错误包含「链」魔法卡）
	local g=Duel.GetMatchingGroup(c19974580.rfilter,tp,LOCATION_GRAVE,0,nil)
	-- 登记本次连锁涉及除外上述全部「链」卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- 执行①效果处理：确认自身仍表侧表示且与效果关联，将我方墓地所有合格的「链」卡全部表侧表示除外，并按实际除外数量每张提升自身攻击力200直到回合结束（注：受rfilter漏检怪兽类型影响会误除外「链」魔法卡，且第45行缺失RESET_DISABLE）
function c19974580.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 处理时重新获取我方墓地中当前满足rfilter的全部「链」卡组（注：会错误包含「链」魔法卡）
	local g=Duel.GetMatchingGroup(c19974580.rfilter,tp,LOCATION_GRAVE,0,nil)
	-- 将上述卡片全部以效果表侧表示除外，并记录实际除外数量ct
	local ct=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if ct>0 then
		-- 这个效果每除外1只怪兽，这张卡的攻击力直到这个回合的结束阶段时上升200。（按2014-07-10官方裁定读作回合结束时）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(ct*200)
		-- 【真缺陷/YGO401】e1为仅作用于自身的攻击力变化效果（EFFECT_TYPE_SINGLE且owner==handler），缺少+RESET_DISABLE。按官方FAQ 18191，自身效果被无效（如技能抽取/无限泡影/效果遮蒙者）后攻击力提升不再适用，且临时无效结束后不应恢复；缺少RESET_DISABLE会导致同回合内临时无效结束或技能抽取离场时攻击力错误回弹。应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- ②效果发动条件：受到战斗伤害的玩家不是自己（即给与对方基本分战斗伤害时）
function c19974580.ddcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- ②效果Target处理：必发效果直接返回true，并登记从对方卡组上方送3张卡去墓地的操作信息
function c19974580.ddtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记本次连锁涉及从对方卡组送3张卡去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,0,0,1-tp,3)
end
-- 执行②效果处理：从对方卡组最上方将3张卡以效果送去墓地
function c19974580.ddop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用引擎接口将对方卡组最上方3张卡以效果送去墓地
	Duel.DiscardDeck(1-tp,3,REASON_EFFECT)
end
