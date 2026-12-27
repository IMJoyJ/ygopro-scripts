--起動兵長コマンドリボルバー
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以自己的场上·墓地最多2只机械族「零件」怪兽为对象才能发动（同名卡最多1张）。这张卡从手卡特殊召唤。那之后，作为对象的自己的「零件」怪兽当作装备卡使用给这张卡装备。
-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽数量×1000。
function c938717.initial_effect(c)
	-- ①：以自己的场上·墓地最多2只机械族「零件」怪兽为对象才能发动（同名卡最多1张）。这张卡从手卡特殊召唤。那之后，作为对象的自己的「零件」怪兽当作装备卡使用给这张卡装备。（这个卡名的①的效果1回合只能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(938717,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,938717)
	e1:SetTarget(c938717.sptg)
	e1:SetOperation(c938717.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽数量×1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(c938717.atkval)
	c:RegisterEffect(e2)
end
-- 装备对象候选过滤条件：位于墓地或场上表侧表示、属于「零件」字段、机械族、可成为本效果对象且满足自己场上唯一性检查（注：缺少not c:IsForbidden()校验，导致第56行存在缺陷）
function c938717.eqfilter(c,e,tp)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsSetCard(0x51) and c:IsRace(RACE_MACHINE) and c:IsCanBeEffectTarget(e) and c:CheckUniqueOnField(tp)
end
-- 效果①的发动检测与目标选择函数：检查主要怪兽区和魔法与陷阱区域空位（最多选2只）、场上·墓地存在合法对象且自身可从手卡特殊召唤
function c938717.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己场上和墓地所有满足eqfilter条件的机械族「零件」怪兽
	local g=Duel.GetMatchingGroup(c938717.eqfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil,e,tp)
	-- 计算本次最多可选择的对象数：取自己魔法与陷阱区域空位数与2的较小值
	local ft=math.min((Duel.GetLocationCount(tp,LOCATION_SZONE)),2)
	-- 发动条件检测：自己主要怪兽区至少有1个空位且魔法与陷阱区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and ft>0
		and g:GetCount()>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 提示控制者选择要装备的「零件」怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让控制者从候选卡群中选择1至ft只卡名互不相同的怪兽（使用aux.dncheck判重）
	local sg=g:SelectSubGroup(tp,aux.dncheck,false,1,ft)
	-- 将选中的怪兽设为当前连锁的对象卡片组
	Duel.SetTargetCard(sg)
	local tg=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	-- 声明当前连锁的操作信息：将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	if tg:GetCount()>0 then
		-- 若选中对象中包含墓地怪兽，声明当前连锁涉及墓地卡片离场的操作信息
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,tg,tg:GetCount(),0,0)
	end
end
-- 处理时对象再校验过滤条件：位于墓地或场上表侧表示且仍与本效果关联（注：同样缺少not c:IsForbidden()校验）
function c938717.tgfilter(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsRelateToEffect(e)
end
-- 效果①的处理函数：先将这张卡从手卡特殊召唤；成功后重新校验对象数量与魔陷区空位，断时点后将对象依次当作装备卡装备给自身并打上标记（注：第56行缺少IsForbidden校验，详见对应注释）
function c938717.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 将这张卡从手卡表侧表示特殊召唤到自己场上，并仅在特殊召唤成功时继续处理装备
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 重新获取当前自己魔法与陷阱区域的可用空位数
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		-- 从连锁对象中筛选出仍位于墓地或场上表侧表示且与本效果关联的怪兽
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c938717.tgfilter,nil,e)
		if ft<g:GetCount() then return end
		-- 使用BreakEffect中断效果，使特殊召唤与随后的装备处理视为不同时进行（对应卡文「那之后」）
		Duel.BreakEffect()
		local tc=g:GetFirst()
		while tc do
			-- 【脚本缺陷 YGO382】场外（墓地）卡经Duel.Equip当作装备卡置入场上，但eqfilter、tgfilter及此处均缺少not c:IsForbidden()校验；ocgcore的field::equip不检查STATUS_FORBIDDEN，违背「禁止令」相关裁定(fid=14185/14310)，被禁止的墓地机械族「零件」怪兽仍可能被错误地装备上场；应在过滤条件中补上not c:IsForbidden()
			Duel.Equip(tp,tc,c,false,true)
			-- 为装备卡注册EFFECT_EQUIP_LIMIT，使其只能装备给这张卡自身（即那只怪兽当作装备卡使用给这张卡装备）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetValue(c938717.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			tc:RegisterFlagEffect(938717,RESET_EVENT+RESETS_STANDARD,0,1)
			tc=g:GetNext()
		end
		-- 完成分步装备处理并触发相关时点
		Duel.EquipComplete()
	end
end
-- 装备限制判断函数：仅允许装备给e:GetOwner()（即这张卡自身）
function c938717.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 攻击力增益卡过滤条件：带有这张卡（938717）效果装备标记的装备卡
function c938717.atkfilter(c)
	return c:GetFlagEffect(938717)~=0
end
-- 计算攻击力上升值：统计自身装备卡中由这张卡效果装备的怪兽数量并乘以1000
function c938717.atkval(e,c)
	return c:GetEquipGroup():FilterCount(c938717.atkfilter,nil)*1000
end
