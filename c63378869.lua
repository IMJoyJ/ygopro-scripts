--狂愛の竜娘アイザ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。给对方场上1只表侧表示怪兽放置1个狂爱指示物。有狂爱指示物放置的怪兽不能作为融合·同调·超量·连接召唤的素材。
-- ②：有狂爱指示物放置的对方怪兽和这张卡进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏，双方受到那个原本攻击力数值的伤害。这张卡在那次战斗阶段结束时破坏。
local s,id,o=GetID()
-- 卡片初始效果注册入口：注册①特殊召唤放置狂爱指示物效果e1，以及②与持有狂爱指示物的怪兽战斗时炸怪双方烧血并战阶结束自毁效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡特殊召唤的场合才能发动。给对方场上1只表侧表示怪兽放置1个狂爱指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.ctcon)
	e1:SetTarget(s.cttg)
	e1:SetOperation(s.ctop)
	c:RegisterEffect(e1)
	-- ②：有狂爱指示物放置的对方怪兽和这张卡进行战斗的伤害步骤开始时才能发动。那只对方怪兽破坏，双方受到那个原本攻击力数值的伤害。这张卡在那次战斗阶段结束时破坏。（注意：e2:SetCategory仅写了CATEGORY_DESTROY，遗漏了CATEGORY_DAMAGE，参见第93行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏对方怪兽"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
s.mentioned_counter={
	[0x106b]=true,
}
-- ①效果发动条件ctcon：确认这张卡的召唤方式为特殊召唤（SUMMON_TYPE_SPECIAL）
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- ①效果目标函数cttg：检查对方场上是否存在可放置狂爱指示物（0x106b）的表侧表示怪兽
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsCanAddCounter(0x106b,1) end
	-- 发动合法性检查：确认对方怪兽区域存在至少1只可以放置1个狂爱指示物的表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x106b,1) end
end
-- ①效果处理函数ctop：让玩家选择对方场上1只可放置狂爱指示物的怪兽，放置1个狂爱指示物并为其附加融合·同调·超量·连接素材限制
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 不取对象地从对方怪兽区域选择1只可以放置1个狂爱指示物的表侧表示怪兽
	local g=Duel.SelectMatchingCard(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x106b,1)
	if g:GetCount()>0 then
		-- 对所选怪兽播放被选中提示动画（Duel.HintSelection）
		Duel.HintSelection(g)
		local tc=g:GetFirst()
		if tc:AddCounter(0x106b,1) then
			-- 有狂爱指示物放置的怪兽不能作为融合·同调·超量·连接召唤的素材。（为目标怪兽依次注册受s.mtcon控制的同调/融合/超量/连接素材限制效果）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			e1:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e1:SetRange(LOCATION_MZONE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetCondition(s.mtcon)
			e1:SetValue(1)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetValue(s.fuslimit)
			e2:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
			tc:RegisterEffect(e2)
			local e3=e1:Clone()
			e3:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
			tc:RegisterEffect(e3)
			local e4=e1:Clone()
			e4:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
			tc:RegisterEffect(e4)
		end
	end
end
-- 素材限制生效条件mtcon：仅当该怪兽上仍存在狂爱指示物（0x106b）时禁止作为素材
function s.mtcon(e)
	return e:GetHandler():GetCounter(0x106b)>0
end
-- 融合素材限制值函数fuslimit：仅当召唤类型为融合召唤（SUMMON_TYPE_FUSION）时禁止作为素材
function s.fuslimit(e,c,st)
	return st==SUMMON_TYPE_FUSION
end
-- ②效果发动条件descon：记录战斗对象bc至LabelObject，检查bc为对方怪兽、持有狂爱指示物且仍与战斗有关联
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	e:SetLabelObject(bc)
	return bc and bc:IsControler(1-tp) and bc:GetCounter(0x106b)>0 and bc:IsRelateToBattle()
end
-- ②效果目标函数destg：设置破坏操作信息，若bc原本攻击力大于0则同时设置双方伤害的操作信息CATEGORY_DAMAGE
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetLabelObject()
	if chk==0 then return bc end
	-- 设置操作信息：破坏对方战斗怪兽bc（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
	if bc:GetTextAttack()>0 then
		-- 当bc原本攻击力大于0时，设置操作信息：给与双方玩家（PLAYER_ALL）等于bc原本攻击力的伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,bc:GetTextAttack())
	end
end
-- ②效果处理函数desop：破坏对方战斗怪兽bc并给与双方其原本攻击力数值的伤害，同时注册战斗阶段结束时破坏本卡自身的延迟效果
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=e:GetHandler():GetBattleTarget()
	-- 确认bc仍与战斗关联、为对方怪兽且成功以效果破坏
	if bc:IsRelateToBattle() and bc:IsType(TYPE_MONSTER) and bc:IsControler(1-tp) and Duel.Destroy(bc,REASON_EFFECT)>0 then
		-- 【静态诊断 YGO402 - 真实脚本缺陷】e2 为入连锁发动型效果（EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O），destg 已设置了 CATEGORY_DAMAGE 操作信息且此处调用 Duel.Damage 给与双方伤害，但第 21 行 e2:SetCategory(CATEGORY_DESTROY) 遗漏了 CATEGORY_DAMAGE。应改为 CATEGORY_DESTROY+CATEGORY_DAMAGE，否则依赖 Effect.IsHasCategory(CATEGORY_DAMAGE) 的效果将无法正确识别本效果
		Duel.Damage(1-tp,bc:GetTextAttack(),REASON_EFFECT,true)
		-- 以效果伤害给与己方等于bc原本攻击力（bc:GetTextAttack()）数值的伤害（is_step=true，与对方伤害同时结算）
		Duel.Damage(tp,bc:GetTextAttack(),REASON_EFFECT,true)
		-- 调用Duel.RDComplete()完成分段伤害结算并统一触发相关时点
		Duel.RDComplete()
	end
	local fid=e:GetHandler():GetFieldID()
	c:RegisterFlagEffect(id,RESET_EVENT+0x47c0000+RESET_PHASE+PHASE_BATTLE,0,1,fid)
	-- 这张卡在那次战斗阶段结束时破坏。（在自身登记带FieldID的标记，并注册无视免疫的全局连续效果de于EVENT_PHASE+PHASE_BATTLE触发desop2）
	local de=Effect.CreateEffect(c)
	de:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	de:SetCode(EVENT_PHASE+PHASE_BATTLE)
	de:SetReset(RESET_PHASE+PHASE_BATTLE)
	de:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	de:SetCountLimit(1)
	de:SetLabel(fid)
	de:SetLabelObject(c)
	de:SetOperation(s.desop2)
	-- 向己方注册于战斗阶段结束时触发的延迟自毁效果de
	Duel.RegisterEffect(de,tp)
end
-- 延迟自毁处理desop2：检查tc仍持有与e:GetLabel()匹配的FieldID标记，若匹配则将其以效果破坏
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local fid=e:GetLabel()
	if tc:GetFlagEffectLabel(id)==fid then
		-- 以效果破坏（REASON_EFFECT）将本卡自身tc破坏
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
