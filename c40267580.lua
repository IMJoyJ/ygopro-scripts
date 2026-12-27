--ブレイン・ジャッカー
-- 效果：
-- 反转：这张卡当作装备卡使用，装备到对方场上的怪兽上。获得这张卡装备的怪兽的控制权。每次对方准备阶段对方基本分回复500。
function c40267580.initial_effect(c)
	-- 反转：这张卡当作装备卡使用，装备到对方场上的怪兽上。获得这张卡装备的怪兽的控制权。（补充提示：e1:SetCategory(CATEGORY_EQUIP) 漏写了 CATEGORY_CONTROL，而 eqtg 中登记了控制权转移的 OperationInfo）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40267580,0))  --"装备获得控制权"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetTarget(c40267580.eqtg)
	e1:SetOperation(c40267580.eqop)
	c:RegisterEffect(e1)
	-- 每次对方准备阶段对方基本分回复500。（注意：e2 完全未调用 SetCategory，缺少 CATEGORY_RECOVER，存在真实缺陷 YGO402）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(40267580,1))  --"LP回复"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c40267580.reccon)
	e2:SetTarget(c40267580.rectg)
	e2:SetOperation(c40267580.recop)
	c:RegisterEffect(e2)
end
-- 定义装备对象筛选条件：表侧表示且控制权可以被改变的怪兽。
function c40267580.filter(c)
	return c:IsFaceup() and c:IsControlerCanBeChanged()
end
-- 反转效果的目标选择与操作信息设置：选择对方场上1只符合条件的怪兽为对象，登记控制权转移与自身装备信息。
function c40267580.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c40267580.filter(chkc) end
	if chk==0 then return true end
	-- 向自己玩家发送选择要改变控制权的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让玩家选择对方怪兽区1只表侧表示且可变更控制权的怪兽作为取对象目标。
	local g=Duel.SelectTarget(tp,c40267580.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记改变控制权的操作信息，目标为选中的对方怪兽。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	-- 登记将自身当作装备卡装备的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义装备限制判定：本卡只能装备给作为效果所有者的目标怪兽。
function c40267580.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 反转效果的处理：若自身未被战斗破坏且仍在场上表侧表示与效果有关联，则装备给目标怪兽，并赋予装备限制与控制权变更效果。
function c40267580.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取反转效果发动时选择的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		-- 确认目标存在、自身未被战斗破坏且仍表侧表示并关联本效果，然后尝试将自身当作装备卡装备给目标。
		and c:IsFaceup() and c:IsRelateToEffect(e) and Duel.Equip(tp,c,tc) then
		-- 获得这张卡装备的怪兽的控制权相关的装备限制绑定：限制本卡只能装备在最初选定的目标怪兽 tc 上。
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c40267580.eqlimit)
		c:RegisterEffect(e1)
		-- 获得这张卡装备的怪兽的控制权：作为装备效果将装备怪兽的控制权设为自己玩家 tp。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_SET_CONTROL)
		e2:SetValue(tp)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		c:RegisterEffect(e2)
	end
end
-- 回复效果的发动条件：当前回合玩家为对方时才满足触发条件。
function c40267580.reccon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为对方的回合（即准备阶段为对方准备阶段）。
	return tp~=Duel.GetTurnPlayer()
end
-- 回复效果的目标设置：将对方设为对象玩家、500设为对象参数，并登记回复基本分的操作信息。
function c40267580.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置效果的对象玩家为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 设置效果的对象参数（回复数值）为500。
	Duel.SetTargetParam(500)
	-- 登记基本分回复的操作信息，目标玩家为对方，回复量为500。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,1-tp,500)
end
-- 回复效果的处理：读取对象玩家与回复量，使对方基本分回复500。（缺陷提示：YGO402，e2 缺少 SetCategory(CATEGORY_RECOVER)）
function c40267580.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出此前设定的对象玩家 p 与回复量 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 【真实缺陷 / YGO402】以效果原因使玩家 p（对方）回复 d（500）基本分，但注册 e2 时完全未调用 SetCategory，缺失 CATEGORY_RECOVER。虽已在 rectg 调用 SetOperationInfo，但依赖 e:GetCategory() 的分类判断会漏判该效果为回复效果。正确做法是在 e2 注册时补充 e2:SetCategory(CATEGORY_RECOVER)。
	Duel.Recover(p,d,REASON_EFFECT)
end
