--終刻起動『D.O.O.M.D.U.R.G.』
-- 效果：
-- ①：自己·对方的准备阶段发动。给与装备怪兽的控制者500伤害。
-- ②：有这张卡装备的「终刻」怪兽或者有这张卡在作为超量素材中的机械族·风属性超量怪兽得到以下效果。
-- ●对方不能把这张卡作为效果的对象。
-- ●自己·对方回合1次，可以发动。自己场上1张其他的表侧表示卡破坏。这张卡在这个回合攻击力上升这张卡的等级·阶级×100，可以直接攻击，进行战斗的伤害步骤结束时破坏。
local s,id,o=GetID()
-- 初始化「终刻起动『终末龙雷』」的卡片效果：添加通用装备魔法框架，注册准备阶段伤害效果e1、装备/超量素材赋予的取对象抗性e2/e3、赋予的诱发即时效果e4（通过e5授予装备怪兽、e6作为超量素材获得），以及使通常怪兽视为效果怪兽的e7~e10
function s.initial_effect(c)
	-- 使用 aux.AddEquipSpellEffect 添加装备魔法卡的通用发动与装备限制（允许装备给己方或对方场上表侧表示怪兽）
	aux.AddEquipSpellEffect(c,true,true,Card.IsFaceup,nil)
	-- ①：自己·对方的准备阶段发动。给与装备怪兽的控制者500伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"给与伤害"
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetCountLimit(1)
	e1:SetCondition(s.damcon)
	e1:SetTarget(s.damtg)
	e1:SetOperation(s.damop)
	c:RegisterEffect(e1)
	-- ②：有这张卡装备的「终刻」怪兽或者有这张卡在作为超量素材中的机械族·风属性超量怪兽得到以下效果。●对方不能把这张卡作为效果的对象。（装备怪兽适用部分）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	-- [语境误报/YGO317，另含冗余旗标] 经核查 ocgcore（card.cpp:2594、field.cpp:2153）与官方裁定：本卡②效果是装备魔法卡向「终刻」怪兽赋予效果，按规则不受魔法效果影响的全抗怪兽本来就不会获得该装备魔法赋予的效果（与 e5 的 EFFECT_TYPE_GRANT 一致，同样受 is_affect_by_effect 限制），因此此处不应添加 EFFECT_FLAG_IGNORE_IMMUNE，否则会使全抗怪兽矛盾地获得第1个●却得不到第2个●。另注：EFFECT_FLAG_SINGLE_RANGE 对 EFFECT_TYPE_EQUIP 属无效/冗余旗标。
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetCondition(s.ibcon)
	e2:SetValue(s.tgoval)
	c:RegisterEffect(e2)
	-- ②：有这张卡装备的「终刻」怪兽或者有这张卡在作为超量素材中的机械族·风属性超量怪兽得到以下效果。●对方不能把这张卡作为效果的对象。（作为超量素材适用部分）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_XMATERIAL)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetCondition(s.tgcon)
	-- 设定抗取对象过滤函数为 aux.tgoval（仅阻止对方玩家的效果以这张卡为对象；注：部分旧工具速查注释将 aux.tgoval 误写为 rp==e:GetHandlerPlayer()，引擎实际限制对方）
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ②：●自己·对方回合1次，可以发动。自己场上1张其他的表侧表示卡破坏。这张卡在这个回合攻击力上升这张卡的等级·阶级×100，可以直接攻击，进行战斗的伤害步骤结束时破坏。（定义待授予的诱发即时效果模板）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"破坏（终刻起动『终末龙雷』）"
	e4:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e4:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.atktg)
	e4:SetOperation(s.atkop)
	-- ②：有这张卡装备的「终刻」怪兽得到上述诱发即时效果（通过 EFFECT_TYPE_GRANT 动态授予装备对象怪兽）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e5:SetRange(LOCATION_SZONE)
	e5:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e5:SetTarget(s.eftg)
	e5:SetLabelObject(e4)
	c:RegisterEffect(e5)
	local e6=e4:Clone()
	e6:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_QUICK_O)
	e6:SetCondition(s.tgcon)
	c:RegisterEffect(e6)
	-- 规则处理补充：当这张卡装备在「终刻」怪兽上时，为装备怪兽追加效果怪兽类型（e7）并移除通常怪兽类型（e8），以确保通常怪兽获得效果后被正确视为效果怪兽
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_EQUIP)
	e7:SetCode(EFFECT_ADD_TYPE)
	e7:SetValue(TYPE_EFFECT)
	e7:SetCondition(s.efcon)
	c:RegisterEffect(e7)
	local e8=e7:Clone()
	e8:SetCode(EFFECT_REMOVE_TYPE)
	e8:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e8)
	-- 规则处理补充：当这张卡作为机械族·风属性超量怪兽的素材时，为该超量怪兽追加效果怪兽类型（e9）并移除通常怪兽类型（e10）
	local e9=Effect.CreateEffect(c)
	e9:SetType(EFFECT_TYPE_XMATERIAL)
	e9:SetCode(EFFECT_ADD_TYPE)
	e9:SetValue(TYPE_EFFECT)
	e9:SetCondition(s.tgcon)
	c:RegisterEffect(e9)
	local e10=e9:Clone()
	e10:SetCode(EFFECT_REMOVE_TYPE)
	e10:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e10)
end
-- 装备赋予抗性 e2 的生效条件：装备对象必须属于「终刻」字段（0x1d2），且装备对象自身的效果未被无效化（not ec:IsDisabled()）
function s.ibcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec:IsSetCard(0x1d2) and not ec:IsDisabled()
end
-- 取对象抗性 e2 的值函数：判定发动效果的玩家 rp 是否不是装备怪兽的控制者（即是否为对方玩家）
function s.tgoval(e,re,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- [真实缺陷/YGO104] 经核查 ocgcore（card.cpp:4062、libcard.cpp:3232），EFFECT_CANNOT_BE_EFFECT_TARGET 的回调参数 rp 来自 core.reason_player；当 rp 为 PLAYER_NONE（非 0/1）时，rp~=ec:GetControler() 会意外成立并返回 true（误判为对方效果）。应改为 return rp==1-ec:GetControler()。
	return rp~=ec:GetControler()
end
-- ①效果的发动条件：当前这张装备魔法必须正装备着怪兽（GetEquipTarget() 返回非 nil）
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget()
end
-- ①效果的目标函数：取得装备怪兽控制者 dp 作为伤害目标玩家，设置参数 500 并登记伤害操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local dp=e:GetHandler():GetEquipTarget():GetControler()
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为装备怪兽的控制者 dp
	Duel.SetTargetPlayer(dp)
	-- 将当前连锁的对象参数设置为伤害数值 500
	Duel.SetTargetParam(500)
	-- 登记操作信息：预计给与玩家 dp 500 点效果伤害（CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,dp,500)
end
-- ①效果的处理函数：读取发动时登记的对象玩家与伤害数值，并给与该数值的效果伤害
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出预先设定的目标玩家 p 与目标参数 d（500）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害（REASON_EFFECT）给与玩家 p d 点（500）伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 授予效果 e5 的目标过滤函数：筛选类型为怪兽、属于「终刻」字段（0x1d2）且正装备着这张卡的怪兽
function s.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x1d2) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- 作为超量素材时的生效条件函数：检查持有该素材的超量怪兽是否为机械族且风属性
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_WIND)
end
-- 授予效果的发动目标函数：检查自己场上是否存在除自身外的表侧表示卡，且自身等级或阶级大于0；满足时登记破坏操作信息并向对方提示选择的效果
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己场上（LOCATION_ONFIELD）除自身外的所有表侧表示卡组 g
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_ONFIELD,0,e:GetHandler())
	if chk==0 then return g:GetCount()>0 and s.lv_or_rk(c)>0 end
	-- 登记操作信息：预计破坏自己场上 g 中 1 张表侧表示卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 向对方玩家提示发动了「终刻起动『终末龙雷』」赋予的破坏效果描述
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,1))  --"破坏（终刻起动『终末龙雷』）"
end
-- 辅助函数：计算攻击力上升值，若怪兽有等级则取等级×100，否则若有阶级则取阶级×100，都没有则返回0
function s.lv_or_rk(c)
	if c:IsLevelAbove(1) then
		return c:GetLevel()*100
	elseif c:IsRankAbove(1) then
		return c:GetRank()*100
	else
		return 0
	end
end
-- 授予效果的处理函数：选自己场上除自身外1张表侧表示卡破坏，随后若自身仍在场上且表侧表示，则注册本回合攻击力上升、可直接攻击及战斗的伤害步骤结束时破坏自身的三个效果
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己玩家发送选择提示：「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己场上选择1张除自身（若仍与本连锁相关）以外的表侧表示卡（允许在满足时破坏本装备魔法本身）
	local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,0,1,1,aux.ExceptThisCard(e))
	if g:GetCount()>0 then
		-- 为选中的卡 g 显示被选择的高亮提示动画
		Duel.HintSelection(g)
		-- 以效果原因（REASON_EFFECT）破坏选中的卡组 g
		Duel.Destroy(g,REASON_EFFECT)
	end
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 这张卡在这个回合攻击力上升这张卡的等级·阶级×100
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(s.lv_or_rk(c))
		-- [真实缺陷/YGO102] e1 在第 135 行已设置了 EFFECT_FLAG_CANNOT_DISABLE，此处又设置了 RESET_DISABLE，二者自相矛盾！经核查 ocgcore（effect.cpp:630-639），effect::reset 处理 RESET_EVENT 时不检查 EFFECT_FLAG_CANNOT_DISABLE，只要 owner==handler（本处均为获得了该效果的怪兽 c），在 c 被无效时 e1 仍会被 RESET_DISABLE 清除。按官方 FAQ 18191 自身攻守变化应随自身被无效而消失，建议移除冗余/矛盾的 EFFECT_FLAG_CANNOT_DISABLE（并注意与下方未设 RESET_DISABLE 的 e2/e3 保持裁定一致性核对）。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 可以直接攻击
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
		-- 进行战斗的伤害步骤结束时破坏。
		local e3=Effect.CreateEffect(c)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_DAMAGE_STEP_END)
		e3:SetOperation(s.desop)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e3)
	end
end
-- 伤害步骤结束时的自毁处理函数：若这张卡仍参与战斗（IsRelateToBattle）且处于表侧表示，则将其以效果原因破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToBattle() and c:IsFaceup() then
		-- 以效果原因（REASON_EFFECT）破坏这张卡自身
		Duel.Destroy(c,REASON_EFFECT)
	end
end
-- 装备追加/移除怪兽类型的生效条件函数：装备怪兽是否属于「终刻」字段（0x1d2）
function s.efcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec:IsSetCard(0x1d2)
end
