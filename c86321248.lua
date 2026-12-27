--古代の機械合成獣
-- 效果：
-- ①：得到为这张卡的召唤而解放的怪兽的以下效果。
-- ●绿色零件：这张卡的攻击力上升300。
-- ●红色零件：这张卡直接攻击给与对方战斗伤害的场合发动。给与对方500伤害。
-- ●黄色零件：这张卡战斗破坏对方怪兽的场合发动。给与对方700伤害。
function c86321248.initial_effect(c)
	-- 记录本卡文本记载了「绿色零件」(41172955)、「红色零件」(86445415)、「黄色零件」(13839120)三个卡名
	aux.AddCodeList(c,41172955,86445415,13839120)
	-- ①：得到为这张卡的召唤而解放的怪兽的以下效果。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_MATERIAL_CHECK)
	e1:SetValue(c86321248.valcheck)
	c:RegisterEffect(e1)
	-- ①：得到为这张卡的召唤而解放的怪兽的以下效果。●绿色零件：这张卡的攻击力上升300。●红色零件：这张卡直接攻击给与对方战斗伤害的场合发动。给与对方500伤害。●黄色零件：这张卡战斗破坏对方怪兽的场合发动。给与对方700伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCondition(c86321248.regcon)
	e2:SetOperation(c86321248.regop)
	c:RegisterEffect(e2)
	e2:SetLabelObject(e1)
end
-- 素材检查回调函数：遍历上级召唤所解放的素材怪兽，若包含绿/红/黄零件则在位掩码 flag 中分别置位 0x1/0x2/0x4 并存入 Label
function c86321248.valcheck(e,c)
	local g=c:GetMaterial()
	local flag=0
	local tc=g:GetFirst()
	while tc do
		local code=tc:GetCode()
		if code==41172955 then flag=bit.bor(flag,0x1)
		elseif code==86445415 then flag=bit.bor(flag,0x2)
		elseif code==13839120 then flag=bit.bor(flag,0x4)
		end
		tc=g:GetNext()
	end
	e:SetLabel(flag)
end
-- 效果注册条件：确认这张卡是通过上级召唤（SUMMON_TYPE_ADVANCE）成功通常召唤的
function c86321248.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 效果注册处理函数：读取素材检查记录的 flag，按解放过的零件分别为自身注册攻击力上升300、直接攻击造成战斗伤害后给予500伤害、战斗破坏对方怪兽后给予700伤害的效果
function c86321248.regop(e,tp,eg,ep,ev,re,r,rp)
	local flag=e:GetLabelObject():GetLabel()
	local c=e:GetHandler()
	if bit.band(flag,0x1)~=0 then
		-- ●绿色零件：这张卡的攻击力上升300。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(300)
		-- 【误报 YGO401】经核对官方裁定（cid=6933），①不是怪兽效果，而「●绿色零件：这张卡的攻击力上升300」属于获得的永续效果，并非 FAQ 18191 针对的发动型自身攻守变化效果。核对 ocgcore/effect.cpp:76 可知，未加 EFFECT_FLAG_CANNOT_DISABLE 时该永续效果会在 STATUS_DISABLED 期间正常被无效，并在临时无效结束后自动恢复；若按报告误加 RESET_DISABLE，反而会在「无限泡影」等临时无效结束后永久抹除该永续效果，造成规则错误。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
	if bit.band(flag,0x2)~=0 then
		-- ●红色零件：这张卡直接攻击给与对方战斗伤害的场合发动。给与对方500伤害。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(86321248,0))  --"给予对方500伤害"
		e1:SetCategory(CATEGORY_DAMAGE)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EVENT_BATTLE_DAMAGE)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
		e1:SetCondition(c86321248.damcon1)
		e1:SetTarget(c86321248.damtg1)
		e1:SetOperation(c86321248.damop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
	if bit.band(flag,0x4)~=0 then
		-- ●黄色零件：这张卡战斗破坏对方怪兽的场合发动。给与对方700伤害。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(86321248,1))  --"给予对方700伤害"
		e1:SetCategory(CATEGORY_DAMAGE)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
		e1:SetCode(EVENT_BATTLE_DESTROYING)
		e1:SetTarget(c86321248.damtg2)
		e1:SetOperation(c86321248.damop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- 红色零件所赋予效果的发动条件：受到战斗伤害的玩家不是自己且本次攻击没有攻击对象（即直接攻击）
function c86321248.damcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查受到战斗伤害的玩家为对方（ep~=tp）且当前无攻击目标（直接攻击）
	return ep~=tp and Duel.GetAttackTarget()==nil
end
-- 红色零件所赋予效果的发动检查与信息设置：必发效果，设定对象玩家为对方、参数为500并登记伤害操作信息
function c86321248.damtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为伤害值 500
	Duel.SetTargetParam(500)
	-- 设置伤害操作信息：预计给与对方 500 点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
-- 黄色零件所赋予效果的发动检查与信息设置：必发效果，设定对象玩家为对方、参数为700并登记伤害操作信息
function c86321248.damtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为伤害值 700
	Duel.SetTargetParam(700)
	-- 设置伤害操作信息：预计给与对方 700 点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,700)
end
-- 红/黄零件伤害效果共用的处理函数：读取连锁记录的对象玩家与伤害数值并造成效果伤害
function c86321248.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家 p 与对象参数（伤害值）d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害（REASON_EFFECT）方式给与玩家 p 数值为 d 的伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
