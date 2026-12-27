--トリックスター・ライトアリーナ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己把「淘气仙星」怪兽连接召唤的场合，以作为那些素材的自己墓地1只「淘气仙星」怪兽为对象才能发动。那只怪兽效果无效守备表示特殊召唤。
-- ②：1回合1次，以对方的魔法与陷阱区域盖放的1张卡为对象才能发动。只要这张卡存在，盖放的那张卡直到结束阶段不能发动，对方在结束阶段必须让那张卡发动或回到手卡。
function c63492244.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己把「淘气仙星」怪兽连接召唤的场合，以作为那些素材的自己墓地1只「淘气仙星」怪兽为对象才能发动。那只怪兽效果无效守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(63492244,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,63492244)
	e2:SetCondition(c63492244.spcon)
	e2:SetTarget(c63492244.sptg)
	e2:SetOperation(c63492244.spop)
	c:RegisterEffect(e2)
	-- ②：1回合1次，以对方的魔法与陷阱区域盖放的1张卡为对象才能发动。只要这张卡存在，盖放的那张卡直到结束阶段不能发动，对方在结束阶段必须让那张卡发动或回到手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(63492244,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,63492245)
	e3:SetTarget(c63492244.target)
	e3:SetOperation(c63492244.operation)
	c:RegisterEffect(e3)
end
-- 发动条件：触发事件的卡片组中第一张怪兽是「淘气仙星」怪兽、以连接召唤方式召唤且召唤玩家为自己
function c63492244.spcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=eg:GetFirst()
	return ec:IsSetCard(0xfb) and ec:IsSummonType(SUMMON_TYPE_LINK) and ec:IsSummonPlayer(tp)
end
-- 特殊召唤对象过滤：位于自己墓地、属于「淘气仙星」字段、可作为此效果的对象且能以表侧守备表示特殊召唤
function c63492244.spfilter(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and c:IsSetCard(0xfb)
		and c:IsCanBeEffectTarget(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的目标处理：获取刚刚连接召唤的怪兽的素材组，用于检验目标转移与发动条件
function c63492244.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local mg=eg:GetFirst():GetMaterial()
	if chkc then return mg:IsContains(chkc) and c63492244.spfilter(chkc,e,tp) end
	-- 发动检查时确认自己主要怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and mg:IsExists(c63492244.spfilter,1,nil,e,tp) end
	-- 提示玩家自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local g=mg:FilterSelect(tp,c63492244.spfilter,1,1,nil,e,tp)
	-- 将选中的素材怪兽设为当前连锁的对象
	Duel.SetTargetCard(g)
	-- 设置当前连锁的操作信息：将选中的1只怪兽特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：将对象怪兽效果无效并以表侧守备表示特殊召唤
function c63492244.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果有关联，则开始以表侧守备表示将其特殊召唤到自己场上
	if tc and tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 那只怪兽效果无效（赋予单体效果无效，在标准事件下重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽效果无效（赋予已发动效果无效，里侧表示时也重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 完成特殊召唤步骤
	Duel.SpecialSummonComplete()
end
-- 对象过滤函数：里侧表示且位于主要魔法与陷阱区域（序号0-4）
function c63492244.cfilter(c)
	return c:IsFacedown() and c:GetSequence()<5
end
-- ②效果的目标处理：选择对方魔陷区盖放的1张卡为对象并记录连锁ID标记
function c63492244.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE) and c63492244.cfilter(chkc) end
	-- 发动检查时确认对方魔法与陷阱区域存在至少1张符合条件的盖放卡（排除本卡自身）
	if chk==0 then return Duel.IsExistingTarget(c63492244.cfilter,tp,0,LOCATION_SZONE,1,e:GetHandler()) end
	-- 提示玩家自己选择对方魔法与陷阱区域盖放的1张卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(63492244,2))  --"请选择对方的魔法与陷阱区域盖放的1张卡"
	-- 让玩家自己从对方魔法与陷阱区域选择1张盖放卡作为对象
	local g=Duel.SelectTarget(tp,c63492244.cfilter,tp,0,LOCATION_SZONE,1,1,e:GetHandler())
	-- 获取当前连锁的唯一ID，用于防止对象被重新盖放或错位
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	g:GetFirst():RegisterFlagEffect(63492245,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1,cid)
end
-- ②效果的处理函数：建立永续对象关系，封锁该盖放卡直到结束阶段并注册结束阶段的解除/回手与连锁清理效果
function c63492244.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象卡
	local tc=Duel.GetFirstTarget()
	-- 获取当前连锁的唯一ID
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	if c:IsRelateToEffect(e) and tc:IsFacedown() and tc:IsRelateToEffect(e) and tc:GetFlagEffectLabel(63492245)==cid then
		c:SetCardTarget(tc)
		e:SetLabelObject(tc)
		c:ResetFlagEffect(63492244)
		tc:ResetFlagEffect(63492244)
		local fid=c:GetFieldID()
		c:RegisterFlagEffect(63492244,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		tc:RegisterFlagEffect(63492244,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 只要这张卡存在，盖放的那张卡直到结束阶段不能发动（给对象卡附加EFFECT_CANNOT_TRIGGER并关联本卡的永续对象状态）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e1:SetLabelObject(tc)
		e1:SetCondition(c63492244.relcon)
		tc:RegisterEffect(e1)
		-- 注册结束阶段解除发动封锁的全局持续效果（通过标记值比对维持与本卡及对象的绑定，效果未无效时在结束阶段重置封锁并提示本卡）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		-- 【真实脚本缺陷/冗余标志 YGO334】e2 通过 Duel.RegisterEffect 注册为全局效果，ocgcore 引擎的全局效果仅响应 RESET_PHASE / RESET_CHAIN，不响应 RESET_EVENT；因此此处的 RESET_EVENT+RESETS_STANDARD 会被引擎忽略，实际仅靠 RESET_PHASE+PHASE_DRAW 到下个抽卡阶段自动过期，以及 endcon 内比对标记并手动 e:Reset() 来提前清理。应删去无效的 RESET_EVENT+RESETS_STANDARD，改为 e2:SetReset(RESET_PHASE+PHASE_DRAW)。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e2:SetLabel(fid)
		e2:SetLabelObject(e1)
		e2:SetCondition(c63492244.endcon)
		e2:SetOperation(c63492244.endop)
		-- 向自己玩家注册结束阶段解除封锁的全局持续效果e2
		Duel.RegisterEffect(e2,tp)
		-- 对方在结束阶段必须让那张卡发动或回到手卡（向对方注册结束阶段的全局持续效果e3，未发动则将其送回手卡）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetCountLimit(1)
		-- 【真实脚本缺陷/冗余标志 YGO334】e3 通过 Duel.RegisterEffect 注册为全局效果，引擎忽略全局效果上的 RESET_EVENT；因此此处的 RESET_EVENT+RESETS_STANDARD 无效，实际仅靠 RESET_PHASE+PHASE_DRAW 到下个抽卡阶段过期，以及 thcon 内比对标记并手动 e:Reset() 来提前清理。应改为 e3:SetReset(RESET_PHASE+PHASE_DRAW)。
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e3:SetLabel(fid)
		e3:SetLabelObject(tc)
		e3:SetCondition(c63492244.thcon)
		e3:SetOperation(c63492244.thop)
		-- 向对方玩家注册结束阶段强制回手的全局持续效果e3
		Duel.RegisterEffect(e3,1-tp)
		-- 注册监听目标卡发动的全局持续效果e4：若对象卡在结束阶段被对方发动，则解除永续对象关联、清除标记并重置e3以取消回手处理
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e4:SetCode(EVENT_CHAINING)
		-- 【真实脚本缺陷/冗余标志 YGO334】e4 通过 Duel.RegisterEffect 注册为全局效果，引擎忽略全局效果上的 RESET_EVENT；因此此处的 RESET_EVENT+RESETS_STANDARD 无效，实际仅依赖 RESET_PHASE+PHASE_DRAW 自动过期。应改为 e4:SetReset(RESET_PHASE+PHASE_DRAW)。
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DRAW)
		e4:SetLabel(fid)
		e4:SetLabelObject(e3)
		e4:SetCondition(c63492244.rstcon)
		e4:SetOperation(c63492244.rstop)
		-- 向自己玩家注册监听目标卡发动连锁的全局持续效果e4
		Duel.RegisterEffect(e4,tp)
	end
end
-- 发动封锁的维持条件：本卡仍将目标设为永续对象，且目标卡仍保有本卡注册的标记
function c63492244.relcon(e)
	return e:GetOwner():IsHasCardTarget(e:GetHandler()) and e:GetHandler():GetFlagEffect(63492244)~=0
end
-- 结束阶段解除封锁的条件：核对本卡与目标卡的标记值是否匹配，若已失效则手动重置自身并返回false；匹配时仅在本卡未被无效的情况下返回true
function c63492244.endcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject():GetLabelObject()
	if tc:GetFlagEffectLabel(63492244)==e:GetLabel()
		and c:GetFlagEffectLabel(63492244)==e:GetLabel() then
		return not c:IsDisabled()
	else
		e:Reset()
		return false
	end
end
-- 结束阶段解除封锁的处理：重置目标卡上的发动封锁效果并提示本卡
function c63492244.endop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	te:Reset()
	-- 高亮显示本卡作为对象动画提示
	Duel.HintSelection(Group.FromCards(e:GetHandler()))
end
-- 结束阶段回手效果的条件：核对本卡与目标卡的标记值是否匹配，若已失效则手动重置自身并返回false；匹配时仅在本卡未被无效的情况下返回true
function c63492244.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(63492244)==e:GetLabel()
		and c:GetFlagEffectLabel(63492244)==e:GetLabel() then
		return not c:IsDisabled()
	else
		e:Reset()
		return false
	end
end
-- 结束阶段回手效果的处理：将目标卡送回持有者手卡
function c63492244.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 以效果原因将目标卡返回持有者手卡
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
end
-- 监听目标卡发动的条件：触发连锁的第一张卡与本卡的标记值均匹配本效果记录的fid
function c63492244.rstcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	return tc:GetFlagEffectLabel(63492244)==e:GetLabel()
		and c:GetFlagEffectLabel(63492244)==e:GetLabel()
end
-- 监听目标卡发动的处理：解除本卡对目标卡的永续对象关联，清除目标卡的标记，并重置结束阶段回手效果e3
function c63492244.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	c:CancelCardTarget(tc)
	tc:ResetFlagEffect(63492244)
	local te=e:GetLabelObject()
	if te then te:Reset() end
end
