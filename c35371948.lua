--トリックスター・ライトステージ
-- 效果：
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「淘气仙星」怪兽加入手卡。
-- ②：1回合1次，以对方的魔法与陷阱区域1张里侧表示卡为对象才能发动。只要这张卡在场地区域存在，那张里侧表示卡直到结束阶段不能发动，对方在结束阶段必须把那张卡发动或送去墓地。
-- ③：每次自己场上的「淘气仙星」怪兽用战斗·效果给与对方伤害，给与对方200伤害。
function c35371948.initial_effect(c)
	-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「淘气仙星」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(c35371948.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以对方的魔法与陷阱区域1张里侧表示卡为对象才能发动。只要这张卡在场地区域存在，那张里侧表示卡直到结束阶段不能发动，对方在结束阶段必须把那张卡发动或送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(35371948,1))  --"限制发动"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c35371948.target)
	e2:SetOperation(c35371948.operation)
	c:RegisterEffect(e2)
	-- ③：每次自己场上的「淘气仙星」怪兽用战斗给与对方伤害，给与对方200伤害（另克隆e4用于效果伤害触发）。
	local e3=Effect.CreateEffect(c)
	-- 为不入连锁的永续触发效果e3设置CATEGORY_DAMAGE。（静态提示[YGO402/Info]：e3为EFFECT_TYPE_CONTINUOUS不入连锁效果，无需设置SetCategory，该调用对连锁category判定无效、属冗余写法；克隆得到的e4同样如此）
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetCondition(c35371948.damcon1)
	e3:SetOperation(c35371948.damop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_DAMAGE)
	e4:SetCondition(c35371948.damcon2)
	c:RegisterEffect(e4)
end
-- ①效果检索筛选条件：卡组中可加入手卡的「淘气仙星」怪兽。
function c35371948.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xfb) and c:IsAbleToHand()
end
-- ①效果（卡发动时）的处理函数。
function c35371948.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中满足条件的「淘气仙星」怪兽。
	local g=Duel.GetMatchingGroup(c35371948.thfilter,tp,LOCATION_DECK,0,nil)
	-- 若卡组存在可检索怪兽，则询问玩家是否从卡组把1只「淘气仙星」怪兽加入手卡。
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(35371948,0)) then  --"是否从卡组把1只「淘气仙星」怪兽加入手卡？"
		-- 向自己发送提示信息：“请选择要加入手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的「淘气仙星」怪兽从卡组加入手卡。
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 将检索加入手卡的卡展示给对方确认。
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- ②效果目标筛选条件：对方魔法与陷阱区域（序号小于5、排除场地区）的里侧表示卡。
function c35371948.cfilter(c)
	return c:IsFacedown() and c:GetSequence()<5
end
-- ②效果的发动确认与取对象（Target）函数，并给目标登记绑定当前ChainID的FlagEffect以防止连锁中变动导致的错位。
function c35371948.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE) and c35371948.cfilter(chkc) end
	-- 检查对方魔法与陷阱区域是否存在至少1张里侧表示的卡可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c35371948.cfilter,tp,0,LOCATION_SZONE,1,e:GetHandler()) end
	-- 向自己发送提示信息：“请选择对方的魔法与陷阱区域盖放的1张卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(35371948,2))  --"请选择对方的魔法与陷阱区域盖放的1张卡"
	-- 让玩家选择对方魔法与陷阱区域1张里侧表示的卡作为对象。
	local g=Duel.SelectTarget(tp,c35371948.cfilter,tp,0,LOCATION_SZONE,1,1,e:GetHandler())
	-- 获取当前正在处理连锁的唯一标识CHAININFO_CHAIN_ID。
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	g:GetFirst():RegisterFlagEffect(35371949,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1,cid)
end
-- ②效果的处理（Operation）函数：建立永续对象关联并注册封锁发动效果e1及结束阶段解除/送墓监听效果e2/e3/e4。
function c35371948.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对方里侧魔陷对象。
	local tc=Duel.GetFirstTarget()
	-- 获取当前连锁的唯一标识CHAININFO_CHAIN_ID。
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	if c:IsRelateToEffect(e) and tc:IsFacedown() and tc:IsRelateToEffect(e) and tc:GetFlagEffectLabel(35371949)==cid then
		c:SetCardTarget(tc)
		e:SetLabelObject(tc)
		c:ResetFlagEffect(35371948)
		tc:ResetFlagEffect(35371948)
		local fid=c:GetFieldID()
		c:RegisterFlagEffect(35371948,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		tc:RegisterFlagEffect(35371948,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 只要这张卡在场地区域存在，那张里侧表示卡直到结束阶段不能发动（EFFECT_CANNOT_TRIGGER）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e1:SetLabelObject(tc)
		e1:SetCondition(c35371948.relcon)
		tc:RegisterEffect(e1)
		-- 注册结束阶段解除发动封锁的全局监听效果e2。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		-- 设置e2的重置标志。（真实缺陷[YGO334/Warning]：e2通过Duel.RegisterEffect注册为全局效果，而ocgcore的field::reset_phase仅处理RESET_PHASE/RESET_CHAIN，RESET_EVENT+RESETS_STANDARD会被引擎忽略、属无效标志；实际离场/重置清理依赖endcon中校验fid并手动e:Reset()，应仅保留RESET_PHASE+PHASE_DRAW）
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e2:SetLabel(fid)
		e2:SetLabelObject(e1)
		e2:SetCondition(c35371948.endcon)
		e2:SetOperation(c35371948.endop)
		-- 将解除封锁的监听效果e2注册给当前玩家。
		Duel.RegisterEffect(e2,tp)
		-- 注册结束阶段若未发动则由对方送去墓地的全局监听效果e3。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetCountLimit(1)
		-- 设置e3的重置标志。（真实缺陷[YGO334/Warning]：e3通过Duel.RegisterEffect注册为全局效果，ocgcore仅对全局效果响应RESET_PHASE/RESET_CHAIN，RESET_EVENT+RESETS_STANDARD会被忽略、属无效标志；实际清理依赖tgcon校验fid并手动e:Reset()，应仅保留RESET_PHASE+PHASE_DRAW）
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e3:SetLabel(fid)
		e3:SetLabelObject(tc)
		e3:SetCondition(c35371948.tgcon)
		e3:SetOperation(c35371948.tgop)
		-- 将结束阶段强制送去墓地的监听效果e3注册给对方玩家。
		Duel.RegisterEffect(e3,1-tp)
		-- 注册监听对象卡一旦发动连锁便解除关联并重置e3的全局监听效果e4。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e4:SetCode(EVENT_CHAINING)
		-- 设置e4的重置标志。（真实缺陷[YGO334/Warning]：e4通过Duel.RegisterEffect注册为全局效果，ocgcore仅对全局效果响应RESET_PHASE/RESET_CHAIN，RESET_EVENT+RESETS_STANDARD会被忽略、属无效标志；应仅保留RESET_PHASE+PHASE_DRAW）
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e4:SetLabel(fid)
		e4:SetLabelObject(e3)
		e4:SetCondition(c35371948.rstcon)
		e4:SetOperation(c35371948.rstop)
		-- 将取消强制送墓监听效果e4注册给当前玩家。
		Duel.RegisterEffect(e4,tp)
	end
end
-- 发动封锁e1的适用条件：确认灯光舞台仍永续指向目标卡且目标卡带有对应FlagEffect。
function c35371948.relcon(e)
	return e:GetOwner():IsHasCardTarget(e:GetHandler()) and e:GetHandler():GetFlagEffect(35371948)~=0
end
-- e2的触发条件：若双方的fid标记仍一致则检查灯光舞台是否被无效；否则自行重置e2。
function c35371948.endcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject():GetLabelObject()
	if tc:GetFlagEffectLabel(35371948)==e:GetLabel()
		and c:GetFlagEffectLabel(35371948)==e:GetLabel() then
		return not c:IsDisabled()
	else
		e:Reset()
		return false
	end
end
-- e2的处理函数：重置封锁发动效果e1并提示选定灯光舞台。
function c35371948.endop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	te:Reset()
	-- 手动显示灯光舞台（e:GetHandler()）的动画提示。
	Duel.HintSelection(Group.FromCards(e:GetHandler()))
end
-- e3的触发条件：若双方的fid标记仍一致则检查灯光舞台是否被无效；否则自行重置e3。
function c35371948.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(35371948)==e:GetLabel()
		and c:GetFlagEffectLabel(35371948)==e:GetLabel() then
		return not c:IsDisabled()
	else
		e:Reset()
		return false
	end
end
-- e3的处理函数：在结束阶段将仍未发动的对象卡按规则送去墓地。
function c35371948.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 以规则原因（REASON_RULE）将对象卡送去墓地。
	Duel.SendtoGrave(tc,REASON_RULE)
end
-- e4的触发条件：检查发动连锁的卡与灯光舞台的fid标记是否一致。
function c35371948.rstcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	return tc:GetFlagEffectLabel(35371948)==e:GetLabel()
		and c:GetFlagEffectLabel(35371948)==e:GetLabel()
end
-- e4的处理函数：取消卡片对象关联、移除对象卡上的FlagEffect并重置强制送墓效果e3。
function c35371948.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	c:CancelCardTarget(tc)
	tc:ResetFlagEffect(35371948)
	local te=e:GetLabelObject()
	if te then te:Reset() end
end
-- ③效果战斗伤害分支的触发条件函数。
function c35371948.damcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 判定受到战斗伤害的是对方、对方LP大于0且造成伤害的怪兽属于「淘气仙星」系列。
	return ep~=tp and Duel.GetLP(1-tp)>0 and eg:GetFirst():IsSetCard(0xfb)
end
-- ③效果效果伤害分支的触发条件函数。
function c35371948.damcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 判定受到伤害的是对方、对方LP大于0且不是战斗伤害、且存在引发效果。
	return ep~=tp and Duel.GetLP(1-tp)>0 and bit.band(r,REASON_BATTLE)==0 and re
		and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsSetCard(0xfb)
end
-- ③效果的处理函数：播放动画提示并给与对方200效果伤害。
function c35371948.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示对方这张卡的不入连锁效果适用（播放动画）。
	Duel.Hint(HINT_CARD,0,35371948)
	-- 给与对方200点效果伤害（REASON_EFFECT）。
	Duel.Damage(1-tp,200,REASON_EFFECT)
end
