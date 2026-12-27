--混沌の戦士 カオス・ソルジャー
-- 效果：
-- 卡名不同的怪兽3只
-- ①：这张卡是已用7星以上的怪兽为素材作连接召唤的场合，这张卡不会被对方的效果破坏，对方不能把这张卡作为效果的对象。
-- ②：这张卡战斗破坏对方怪兽时，可以从以下效果选择1个发动。
-- ●这张卡的攻击力上升1500。
-- ●这张卡在下次的自己回合的战斗阶段中可以作2次攻击。
-- ●场上1张卡除外。
function c49202162.initial_effect(c)
	-- 添加连接召唤手续：需要3只满足 lcheck（卡名不同）的怪兽作为连接素材。
	aux.AddLinkProcedure(c,nil,3,3,c49202162.lcheck)
	c:EnableReviveLimit()
	-- 注册连接召唤成功时的连续记录效果 e1：若通过 ValCheck 确认使用了7星以上怪兽作为素材，则为自身添加标记 49202162 与客户端提示。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c49202162.regcon)
	e1:SetOperation(c49202162.regop)
	c:RegisterEffect(e1)
	-- 注册素材检查效果 e2：在连接召唤时检查素材中是否存在7星以上的怪兽，并将结果（1或0）写入 e1 的 Label。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(c49202162.valcheck)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- ①：这张卡是已用7星以上的怪兽为素材作连接召唤的场合，对方不能把这张卡作为效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c49202162.tgcon)
	-- 设置取对象抗性的过滤值 aux.tgoval（仅阻止对方效果把这张卡作为对象）。
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ①：这张卡是已用7星以上的怪兽为素材作连接召唤的场合，这张卡不会被对方的效果破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c49202162.tgcon)
	-- 设置效破抗性的过滤值 aux.indoval（仅阻止对方效果破坏这张卡）。
	e4:SetValue(aux.indoval)
	c:RegisterEffect(e4)
	-- ②：这张卡战斗破坏对方怪兽时，可以从以下效果选择1个发动。●这张卡的攻击力上升1500。●这张卡在下次的自己回合的战斗阶段中可以作2次攻击。●场上1张卡除外。【真实脚本缺陷 YGO402】第43行 e5:SetCategory(CATEGORY_DESTROY) 完全写错：三个选项均不包含破坏效果，实际缺少 CATEGORY_REMOVE（第111行调用 Duel.Remove）及 CATEGORY_ATKCHANGE（选项1提升攻击力），应修正分类并在 efftg 中补全对应 SetOperationInfo。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(49202162,0))  --"选择效果发动"
	-- 设置发动型效果 e5 的效果分类。【真实脚本缺陷 YGO402】此处声明了 CATEGORY_DESTROY，但 e5 的三个分支分别为加攻1500、下回合2次攻击与场上1张卡除外，完全不涉及破坏操作，疑似复制模板残留或分类写错；同时漏写了 CATEGORY_REMOVE（以及 CATEGORY_ATKCHANGE）。正确做法是修正 SetCategory（如在 efftg 按所选选项动态设置分类并登记对应操作信息）。
	e5:SetCategory(CATEGORY_DESTROY)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	-- 设置②效果的发动条件为 aux.bdocon（与本次战斗关联且战斗破坏的是对方怪兽）。
	e5:SetCondition(aux.bdocon)
	e5:SetTarget(c49202162.efftg)
	e5:SetOperation(c49202162.effop)
	c:RegisterEffect(e5)
end
-- 连接素材组合检查函数：要求所选素材的连接卡名种类数等于素材数量（即卡名全部不同）。
function c49202162.lcheck(g,lc)
	return g:GetClassCount(Card.GetLinkCode)==g:GetCount()
end
-- 记录效果的触发条件：这张卡是连接召唤出场的且 e2 传递的 Label 为1（素材含7星以上怪兽）。
function c49202162.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) and e:GetLabel()==1
end
-- 记录效果的处理：为自身注册标记 49202162 及客户端提示“使用7星以上的怪兽为素材连接召唤”，离场或变为里侧时重置。
function c49202162.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(49202162,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(49202162,4))  --"使用7星以上的怪兽为素材连接召唤"
end
-- ①效果（抗取对象/抗效破）的适用条件：确认自身带有使用7星以上怪兽连接召唤的标记 49202162。
function c49202162.tgcon(e)
	return e:GetHandler():GetFlagEffect(49202162)>0
end
-- ②效果的目标函数：根据当前是否已预约2次攻击（b2）及场上是否存在可除外的卡（b3）列出可选分支，让玩家选择并记录到 Label（注意：未按所选选项设置 SetOperationInfo，尤其 op==2 缺少 CATEGORY_REMOVE）。
function c49202162.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b2=c:GetFlagEffect(49202163)==0
	-- 检查双方场上是否存在至少1张可以除外的卡，决定选项3是否可选。
	local b3=Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	if chk==0 then return true end
	local op=0
	if b2 and b3 then
		-- 三项皆可选时，让玩家在“攻击力上升”“2次攻击”“场上1张卡除外”中选择其一（返回 0/1/2）。
		op=Duel.SelectOption(tp,aux.Stringid(49202162,1),aux.Stringid(49202162,2),aux.Stringid(49202162,3))  --"攻击力上升/2次攻击/场上1张卡除外"
	elseif b2 then
		-- 仅有前两项可选时，让玩家在“攻击力上升”“2次攻击”中选择其一（返回 0/1）。
		op=Duel.SelectOption(tp,aux.Stringid(49202162,1),aux.Stringid(49202162,2))  --"攻击力上升/2次攻击"
	elseif b3 then
		-- 仅有选项1和选项3可选时，让玩家选择并乘以2映射为 op 值（0 或 2）。
		op=Duel.SelectOption(tp,aux.Stringid(49202162,1),aux.Stringid(49202162,3))*2  --"攻击力上升/场上1张卡除外"
	else
		-- 其余两项均不可选时，强制让玩家确认选择“攻击力上升”（返回 0）。
		op=Duel.SelectOption(tp,aux.Stringid(49202162,1))  --"攻击力上升"
	end
	e:SetLabel(op)
end
-- ②效果的处理函数：按发动时选定的分支 op 执行对应效果（0=永久加攻1500，1=下次己方回合可作2次攻击，2=不取对象除外场上1张卡）。【真实脚本缺陷 YGO402】op==2 分支调用了 Duel.Remove，但 e5:SetCategory 未包含 CATEGORY_REMOVE（错写为 CATEGORY_DESTROY）。
function c49202162.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	if op==0 then
		if c:IsFaceup() and c:IsRelateToEffect(e) then
			-- ●这张卡的攻击力上升1500。为自身注册单卡攻击力上升效果，离场或被无效时重置。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(1500)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	elseif op==1 then
		if c:IsFaceup() and c:IsRelateToEffect(e) then
			local tct=0
			-- 若当前是自己回合，则将额外计数 tct 设为1（使重置跨过本回合，准确覆盖下次自己回合的结束阶段）。
			if Duel.GetTurnPlayer()==tp then tct=1 end
			-- ●这张卡在下次的自己回合的战斗阶段中可以作2次攻击。通过记录发动时的回合数并在 eacon 判定回合数不同来保证仅在下次自己回合生效，并配合标记 49202163 防止重复选择该选项。
			local e1=Effect.CreateEffect(c)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EXTRA_ATTACK)
			e1:SetCondition(c49202162.eacon)
			-- 将当前决斗回合数记录到效果 Label，用于后续判定是否已进入下次自己的回合。
			e1:SetLabel(Duel.GetTurnCount())
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,1+tct)
			c:RegisterEffect(e1)
			c:RegisterFlagEffect(49202163,RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END,0,1+tct)
		end
	else
		-- 向自己发送选择提示信息：“请选择要除外的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从双方场上选择1张可以除外的卡（不取对象）。
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			-- 将选中的卡以表侧表示除外。【真实脚本缺陷 YGO402】发动型效果 e5 的 SetCategory 错写为 CATEGORY_DESTROY，未包含 CATEGORY_REMOVE；依赖分类检测的效果无法识别该效果会执行除外，应修正 e5 的 SetCategory 并在 efftg 登记 CATEGORY_REMOVE 操作信息。
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- 2次攻击效果的生效条件函数：只有当前回合数不等于发动时的回合数时才生效。
function c49202162.eacon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合数是否已不同于记录的发动回合数。
	return Duel.GetTurnCount()~=e:GetLabel()
end
-- 素材检查函数：检测连接素材中是否存在等级7星以上的怪兽，结果存入 e1 的 Label（1=存在，0=不存在）。
function c49202162.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsLevelAbove,1,nil,7) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
