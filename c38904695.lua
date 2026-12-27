--インフェルニティ・ヘル・デーモン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：1回合1次，以场上1张表侧表示的卡为对象才能发动。那张卡的效果直到回合结束时无效。自己手卡是0张的场合，可以再把那张卡破坏。
-- ②：只要自己手卡是0张，这张卡用和对方怪兽的战斗给与对方的战斗伤害变成2倍。
-- ③：这张卡为同调素材的暗属性同调怪兽在同1次的战斗阶段中最多2次可以向怪兽攻击。
function c38904695.initial_effect(c)
	-- 调整＋调整以外的怪兽1只以上（注册同调召唤手续，至少1只非调整怪兽）
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：1回合1次，以场上1张表侧表示的卡为对象才能发动。那张卡的效果直到回合结束时无效。自己手卡是0张的场合，可以再把那张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38904695,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c38904695.distg)
	e1:SetOperation(c38904695.disop)
	c:RegisterEffect(e1)
	-- ②：只要自己手卡是0张，这张卡用和对方怪兽的战斗给与对方的战斗伤害变成2倍。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e2:SetCondition(c38904695.damcon)
	-- 设置战斗伤害倍增函数：使对方（1）受到的战斗伤害变成2倍（DOUBLE_DAMAGE）
	e2:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
	c:RegisterEffect(e2)
	-- ③：这张卡为同调素材的暗属性同调怪兽在同1次的战斗阶段中最多2次可以向怪兽攻击。（脚本缺陷[YGO302]：exaop内创建单卡效果e1时调用了SetRange但未设置EFFECT_FLAG_SINGLE_RANGE）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_EVENT_PLAYER)
	e3:SetCondition(c38904695.exacon)
	e3:SetOperation(c38904695.exaop)
	c:RegisterEffect(e3)
end
-- 定义①效果的Target函数c38904695.distg：取双方场上1张可被无效的表侧表示卡为对象，并登记CATEGORY_DISABLE操作信息
function c38904695.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：检查新对象chkc位于场上且满足aux.NegateAnyFilter（表侧可无效）
	if chkc then return chkc:IsOnField() and aux.NegateAnyFilter(chkc) end
	-- 在chk==0时检查双方场上是否存在至少1张满足aux.NegateAnyFilter且可被取对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择提示：请选择要无效的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家在双方场上选择1张可被无效的表侧卡作为发动对象
	local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记当前连锁的无效效果操作信息，对象为所选卡g（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 定义①效果的Operation函数c38904695.disop：无效对象卡直到回合结束时，若自己手卡为0张则可选将其破坏
function c38904695.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的发动对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsCanBeDisabledByEffect(e,false) then
		-- 使与tc相关且在同一连锁中的效果无效化，里侧表示时重置
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那张卡的效果直到回合结束时无效。（施加EFFECT_DISABLE，无效怪兽等卡片效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那张卡的效果直到回合结束时无效。（施加EFFECT_DISABLE_EFFECT，无效卡片已发动效果的适用）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若对象tc是陷阱怪兽，则追加施加EFFECT_DISABLE_TRAPMONSTER使其陷阱怪兽效果也被无效直到回合结束时
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
		-- 检查自己手卡数量是否为0，若为0则弹出是/否提示让玩家决定是否追加破坏该对象卡
		if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)==0 and Duel.SelectYesNo(tp,aux.Stringid(38904695,1)) then  --"是否破坏？"
			-- 调用Duel.BreakEffect()中断效果处理，使后续破坏与前面的无效视为不同时处理
			Duel.BreakEffect()
			-- 将对象卡tc以效果原因破坏
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
-- 定义②效果的适用条件函数c38904695.damcon：检查本卡存在战斗目标（与对方怪兽战斗）且自己手卡为0张
function c38904695.damcon(e)
	-- 判定本卡当前是否有战斗对象（GetBattleTarget()~=nil）且自己手卡数量为0
	return e:GetHandler():GetBattleTarget()~=nil and Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)==0
end
-- 定义③效果的触发条件函数c38904695.exacon：检查本次作为素材的原因是否为同调召唤（REASON_SYNCHRO）且被同调召唤的怪兽为暗属性
function c38904695.exacon(e,tp,eg,ep,ev,re,r,rp)
	return r==REASON_SYNCHRO and e:GetHandler():GetReasonCard():IsAttribute(ATTRIBUTE_DARK)
end
-- 定义③效果的Operation函数c38904695.exaop：给以本卡为同调素材的暗属性同调怪兽赋予最多2次向怪兽攻击的单卡效果及客户端提示（脚本缺陷[YGO302]：第87行SetRange缺少EFFECT_FLAG_SINGLE_RANGE）
function c38904695.exaop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=c:GetReasonCard()
	-- 这张卡为同调素材的暗属性同调怪兽在同1次的战斗阶段中最多2次可以向怪兽攻击。（为rc注册EFFECT_EXTRA_ATTACK_MONSTER且value=1，离场等标准事件重置）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38904695,2))  --"「永火地狱恶魔」为同调素材"
	e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	-- [确认缺陷/YGO302] 为单卡效果e1设置生效范围LOCATION_MZONE。错误原因：在ocgcore（effect.cpp）中，EFFECT_TYPE_SINGLE效果仅当设置了EFFECT_FLAG_SINGLE_RANGE标志时才会检查in_range/STATUS_EFFECT_ENABLED/表侧状态，否则SetRange完全不生效。实战影响：由于该效果为EFFECT_EXTRA_ATTACK_MONSTER且带RESET_EVENT+RESETS_STANDARD，实战中通常仅在怪兽区攻击时判定并随离场重置，实际副作用较小，但代码层面属于无效的范围限制。正确思路：补充EFFECT_FLAG_SINGLE_RANGE，或移除冗余的SetRange调用。
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	rc:RegisterEffect(e1,true)
end
