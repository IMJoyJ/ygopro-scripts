--エーリアン・グレイ
-- 效果：
-- 反转：对方场上表侧表示存在的1只怪兽放置1个A指示物。放置有A指示物的怪兽和名字带有「外星」的怪兽战斗的场合，每有1个A指示物攻击力·守备力下降300。此外，反转的这张卡被战斗破坏送去墓地时，从自己卡组抽1张卡。
function c62437709.initial_effect(c)
	-- 反转：对方场上表侧表示存在的1只怪兽放置1个A指示物。（【真实脚本缺陷 / YGO319】target 中 SelectTarget 与 chkc 校验仅检查 IsFaceup，缺少 IsCanAddCounter(0x100e,1) 校验。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetTarget(c62437709.target)
	e1:SetOperation(c62437709.operation)
	c:RegisterEffect(e1)
	-- 内部辅助永续效果（不入连锁）：这张卡反转时给予自身不可被无效的标记，用于后续判断是否「反转的这张卡」被战斗破坏送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_FLIP)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(c62437709.flop)
	c:RegisterEffect(e2)
	-- 此外，反转的这张卡被战斗破坏送去墓地时，从自己卡组抽1张卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(62437709,0))  --"抽卡"
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetCondition(c62437709.drcon)
	e3:SetTarget(c62437709.drtg)
	e3:SetOperation(c62437709.drop)
	c:RegisterEffect(e3)
	-- 放置有A指示物的怪兽和名字带有「外星」的怪兽战斗的场合，每有1个A指示物攻击力·守备力下降300。（e4 负责降低攻击力，e5 克隆负责降低守备力。）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e4:SetCondition(c62437709.adcon)
	e4:SetTarget(c62437709.adtg)
	e4:SetValue(c62437709.adval)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
end
c62437709.counter_add_list={0x100e}
c62437709.mentioned_counter={
	[0x100e]=true,
}
-- 定义反转效果的发动检查与取对象函数 c62437709.target：必发效果 chk==0 恒返回 true，但 chkc 分支和 SelectTarget 仅检查 IsFaceup，缺少 IsCanAddCounter(0x100e,1) 校验。
function c62437709.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	if chk==0 then return true end
	-- 向自己发送选择表侧表示怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在对方怪兽区选择1只表侧表示怪兽作为对象。【真实脚本缺陷 / YGO319】筛选条件仅使用 Card.IsFaceup 而缺少 Card:IsCanAddCounter(0x100e,1) 校验；若对方场上存在不能放置A指示物的表侧怪兽，玩家仍会将其选为对象导致处理时无法放置指示物。应改为同时校验 IsFaceup() 与 IsCanAddCounter(0x100e,1) 的筛选函数（chkc 分支同理）。
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：声明将对选中的对象怪兽放置1个A指示物（0x100e）。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,g,1,0x100e,1)
end
-- 定义反转效果的处理函数 c62437709.operation：若对象怪兽仍为表侧表示且与效果有联系，则给其放置1个A指示物。
function c62437709.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取反转效果发动时所取的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		tc:AddCounter(0x100e,1)
	end
end
-- 为自身注册「已反转」标记（RESET_EVENT+0x17a0000 使其被战斗破坏送去墓地后依然保留标记，离场回手卡/卡组等则重置）。
function c62437709.flop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(62437709,RESET_EVENT+0x17a0000,0,0)
end
-- 定义抽卡效果的发动条件 c62437709.drcon：自身因战斗破坏送去墓地，且保有已反转的标记。
function c62437709.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsReason(REASON_BATTLE)
		and e:GetHandler():GetFlagEffect(62437709)~=0
end
-- 定义抽卡效果的发动检查函数 c62437709.drtg：必发效果 chk==0 返回 true，设置对象玩家为自己、参数为1并声明抽卡操作信息。
function c62437709.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为效果控制者（自己）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1（抽1张卡）。
	Duel.SetTargetParam(1)
	-- 设置操作信息：声明将由自己抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义抽卡效果的处理函数 c62437709.drop：读取连锁的对象玩家和抽卡数量参数并执行抽卡。
function c62437709.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家 p 与抽卡数量 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 通过效果抽 d 张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 定义攻守下降效果的适用条件 c62437709.adcon：仅在存在攻击对象的伤害计算时适用。
function c62437709.adcon(e)
	-- 检查当前阶段是否为伤害计算时（PHASE_DAMAGE_CAL）且存在被攻击怪兽（排除直接攻击）。
	return Duel.GetCurrentPhase()==PHASE_DAMAGE_CAL and Duel.GetAttackTarget()
end
-- 定义攻守下降效果的影响目标函数 c62437709.adtg：判断怪兽是否正在与「外星」字段（0xc）怪兽战斗且自身放有A指示物。
function c62437709.adtg(e,c)
	local bc=c:GetBattleTarget()
	return bc and c:GetCounter(0x100e)~=0 and bc:IsSetCard(0xc)
end
-- 定义攻守下降数值函数 c62437709.adval：按该怪兽身上的A指示物数量，每个下降300点攻击力/守备力。
function c62437709.adval(e,c)
	return c:GetCounter(0x100e)*-300
end
