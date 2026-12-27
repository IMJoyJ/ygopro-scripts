--集いし願い
-- 效果：
-- ①：自己墓地有龙族同调怪兽5种类以上存在的场合才能发动。从额外卡组把1只「星尘龙」当作同调召唤作特殊召唤，把这张卡装备。这个效果特殊召唤的怪兽在结束阶段除外。
-- ②：装备怪兽的攻击力上升自己墓地的龙族同调怪兽的攻击力的合计数值。
-- ③：每次装备怪兽战斗破坏对方怪兽，把自己墓地1只龙族同调怪兽除外才能发动。装备怪兽向对方怪兽可以继续攻击。
function c20007374.initial_effect(c)
	-- 记录该卡效果文本中提及了「星尘龙」（44508094）
	aux.AddCodeList(c,44508094)
	-- ①：自己墓地有龙族同调怪兽5种类以上存在的场合才能发动。从额外卡组把1只「星尘龙」当作同调召唤作特殊召唤，把这张卡装备。这个效果特殊召唤的怪兽在结束阶段除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c20007374.condition)
	e1:SetCost(c20007374.cost)
	e1:SetTarget(c20007374.target)
	e1:SetOperation(c20007374.activate)
	c:RegisterEffect(e1)
	-- ②：装备怪兽的攻击力上升自己墓地的龙族同调怪兽的攻击力的合计数值。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(c20007374.atkval)
	c:RegisterEffect(e2)
	-- ③：每次装备怪兽战斗破坏对方怪兽，把自己墓地1只龙族同调怪兽除外才能发动。装备怪兽向对方怪兽可以继续攻击。（注：关联的 cacon 条件存在缺陷，未校验装备怪兽控制者或被破坏怪兽的原控制者是否为对方）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(20007374,0))
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c20007374.cacon)
	e4:SetCost(c20007374.cacost)
	e4:SetTarget(c20007374.catg)
	e4:SetOperation(c20007374.caop)
	c:RegisterEffect(e4)
end
-- 过滤条件：筛选龙族同调怪兽
function c20007374.cfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON)
end
-- 发动条件：检查自己墓地的龙族同调怪兽是否达到5种类以上
function c20007374.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地中所有龙族同调怪兽
	local g=Duel.GetMatchingGroup(c20007374.cfilter,tp,LOCATION_GRAVE,0,nil)
	return g:GetClassCount(Card.GetCode)>=5
end
-- 发动代价：处理通常陷阱作为装备卡留在场上的状态，并监听本连锁是否被无效
function c20007374.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前连锁的唯一标识（CHAININFO_CHAIN_ID）
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 处理「把这张卡装备」的前置步骤：为这张卡附加誓约型留在场上效果（持续至连锁结束）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 监听连锁效果无效事件：若本卡的发动效果被无效，则取消留在场上状态以送去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c20007374.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 将监听连锁无效的辅助效果注册给发动玩家
	Duel.RegisterEffect(e2,tp)
end
-- 辅助操作：当本连锁被无效且此卡仍与连锁相关联时，取消其留在场上的状态
function c20007374.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效连锁的唯一标识（CHAININFO_CHAIN_ID）
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 过滤条件：筛选额外卡组中可当作同调召唤特殊召唤且存在可用额外怪兽区格子的「星尘龙」
function c20007374.filter(c,e,tp)
	return c:IsCode(44508094) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查自己场上是否存在可供该额外卡组怪兽特殊召唤的空余格子
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 发动目标与合法性检查：确认已支付代价、满足必须作为同调素材的限制，且额外卡组存在可特召的「星尘龙」
function c20007374.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查是否存在「必须作为同调素材」的限制效果
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查额外卡组是否存在满足条件且可特殊召唤的「星尘龙」
		and Duel.IsExistingMatchingCard(c20007374.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置操作信息：预计从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理：从额外卡组选择1只「星尘龙」当作同调召唤作特殊召唤，将这张卡装备并注册结束阶段除外的处理
function c20007374.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 再次检查是否存在「必须作为同调素材」的限制效果
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 提示发动玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从额外卡组选择1只符合条件的「星尘龙」
	local g=Duel.SelectMatchingCard(tp,c20007374.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		tc:SetMaterial(nil)
		-- 分步将选中的「星尘龙」当作同调召唤表侧表示特殊召唤到自己场上
		Duel.SpecialSummonStep(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)
		if c:IsRelateToEffect(e) and not c:IsStatus(STATUS_LEAVE_CONFIRMED) then
			-- 将这张卡作为装备卡装备给特殊召唤的「星尘龙」
			Duel.Equip(tp,c,tc)
			-- 把这张卡装备给特殊召唤的「星尘龙」（设置装备对象限制为效果创建者即该怪兽本身）
			local e1=Effect.CreateEffect(tc)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c20007374.eqlimit)
			c:RegisterEffect(e1)
		end
		local fid=c:GetFieldID()
		tc:RegisterFlagEffect(20007374,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		-- 这个效果特殊召唤的怪兽在结束阶段除外。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetCountLimit(1)
		e2:SetLabel(fid)
		e2:SetLabelObject(tc)
		e2:SetCondition(c20007374.rmcon)
		e2:SetOperation(c20007374.rmop)
		-- 将结束阶段除外的延迟效果注册给发动玩家
		Duel.RegisterEffect(e2,tp)
		-- 完成分步特殊召唤流程
		Duel.SpecialSummonComplete()
		tc:CompleteProcedure()
	elseif c:IsRelateToEffect(e) and not c:IsStatus(STATUS_LEAVE_CONFIRMED) then
		c:CancelToGrave(false)
	end
end
-- 装备限制函数：仅允许装备给最初特殊召唤的那只「星尘龙」（未限制其控制者必须为己方）
function c20007374.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 结束阶段除外效果的条件：核对怪兽身上的标记标签是否一致，不一致则重置该延迟效果
function c20007374.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(20007374)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段除外效果的处理：将该「星尘龙」表侧表示除外
function c20007374.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将特殊召唤的「星尘龙」以效果原因表侧表示除外
	Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
end
-- 过滤条件：筛选攻击力大于0的龙族同调怪兽
function c20007374.atkfilter(c)
	return c20007374.cfilter(c) and c:GetAttack()>0
end
-- 计算装备怪兽的攻击力上升值：统计自己墓地所有攻击力大于0的龙族同调怪兽攻击力之和
function c20007374.atkval(e,c)
	-- 获取自己墓地中所有攻击力大于0的龙族同调怪兽
	local g=Duel.GetMatchingGroup(c20007374.atkfilter,e:GetHandlerPlayer(),LOCATION_GRAVE,0,nil)
	return g:GetSum(Card.GetAttack)
end
-- 连击效果发动条件：检查战斗破坏怪兽的怪兽中是否包含装备怪兽（缺陷：未校验控制者，装备怪兽被转移给对方后破坏己方怪兽也会误触发）
function c20007374.cacon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 【真实脚本缺陷/YGO398】卡文③写明「战斗破坏对方怪兽」，但装备限制 eqlimit 未限定控制者为己方，且此处仅检查 ec and eg:IsContains(ec)，未校验被破坏怪兽的原控制者为对方或装备怪兽控制者为己方；当装备怪兽控制权转移给对方并战斗破坏己方怪兽时也会误触发③效果（建议补充 bc=ec:GetBattleTarget() 并判定 bc:IsPreviousControler(1-tp)）
	return ec and eg:IsContains(ec)
end
-- 过滤条件：筛选自己墓地中可作为代价除外的龙族同调怪兽
function c20007374.cafilter(c)
	return c20007374.cfilter(c) and c:IsAbleToRemoveAsCost()
end
-- 发动代价：选择自己墓地1只龙族同调怪兽除外
function c20007374.cacost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在可作为代价除外的龙族同调怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c20007374.cafilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示发动玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家从自己墓地选择1只符合条件的龙族同调怪兽
	local g=Duel.SelectMatchingCard(tp,c20007374.cafilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的龙族同调怪兽以代价原因表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 连击效果的目标检查：确认装备怪兽当前满足可追加连续攻击的条件
function c20007374.catg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if chk==0 then return ec:IsChainAttackable(0,true) end
end
-- 连击效果的处理：使装备怪兽可以继续攻击，并附加本战斗阶段不能直接攻击的限制
function c20007374.caop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if not ec:IsRelateToBattle() then return end
	-- 使装备怪兽获得再进行1次攻击的机会
	Duel.ChainAttack()
	-- 装备怪兽向对方怪兽可以继续攻击。（限制本战斗阶段不能直接攻击）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE+PHASE_DAMAGE_CAL)
	ec:RegisterEffect(e1)
end
