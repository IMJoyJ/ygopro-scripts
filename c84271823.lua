--落消しのパズロミノ
-- 效果：
-- 等级不同的怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡已在怪兽区域存在的状态，这张卡所连接区有怪兽表侧表示特殊召唤的场合，宣言1～8的任意等级才能发动。那只怪兽直到回合结束时变成宣言的等级。
-- ②：从自己和对方的场上以相同等级的怪兽各1只为对象才能发动。那些怪兽破坏。
function c84271823.initial_effect(c)
	-- 为这张卡添加连接召唤手续：需要2只拥有等级且等级各不相同的怪兽作为连接素材
	aux.AddLinkProcedure(c,c84271823.mfilter,2,2,c84271823.lcheck)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡已在怪兽区域存在的状态，这张卡所连接区有怪兽表侧表示特殊召唤的场合，宣言1～8的任意等级才能发动。那只怪兽直到回合结束时变成宣言的等级。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84271823,0))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,84271823)
	e1:SetCondition(c84271823.lvcon)
	e1:SetTarget(c84271823.lvtg)
	e1:SetOperation(c84271823.lvop)
	c:RegisterEffect(e1)
	-- ②：从自己和对方的场上以相同等级的怪兽各1只为对象才能发动。那些怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84271823,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1,84271824)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c84271823.destg)
	e2:SetOperation(c84271823.desop)
	c:RegisterEffect(e2)
end
-- 连接素材个体过滤：必须是拥有等级（等级0以上，排除超量/连接怪兽）的怪兽
function c84271823.mfilter(c)
	return c:IsLevelAbove(0)
end
-- 连接素材整体校验：所选素材组中不同等级的种类数等于素材数量，即等级各不相同
function c84271823.lcheck(g,lc)
	return g:GetClassCount(Card.GetLevel)==g:GetCount()
end
-- 触发事件过滤：必须是表侧表示、拥有等级且位于当前连接区卡片组中的怪兽
function c84271823.cfilter(c,lg)
	return c:IsFaceup() and c:IsLevelAbove(0) and lg:IsContains(c)
end
-- 效果①的发动条件：自身不在本次特殊召唤的卡组内，且本次特殊召唤的卡中至少有1只符合cfilter的怪兽位于这张卡所连接区
function c84271823.lvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本缺陷/YGO396】仅用 c:GetLinkedGroup() 检查当前仍在连接区场上的怪兽，未配合 GetLinkedZone + GetPreviousSequence/GetPreviousLocation 检查召唤后立刻离场的怪兽。若连接区怪兽特殊召唤后在触发前立刻离场（如彼岸自爆等场景），lg:IsContains(c) 会返回 false 导致漏触发。应同时结合连接区位掩码校验已离场怪兽。
	return not eg:IsContains(c) and eg:IsExists(c84271823.cfilter,1,nil,c:GetLinkedGroup())
end
-- 效果①的对象/宣言处理：发动时记录符合条件的连接区怪兽组，剔除其中已有的等级后在1～8中宣言1个等级并保存至Label/LabelObject
function c84271823.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local g=eg:Filter(c84271823.cfilter,nil,c:GetLinkedGroup())
	g:KeepAlive()
	local ct={}
	for i=1,8 do
		if not g:IsExists(Card.IsLevel,1,nil,i) then table.insert(ct,i) end
	end
	-- 向自己玩家发送提示：请选择等级
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LVRANK)
	-- 让自己在已排除当前触发怪兽现有等级的1～8候选数字中宣言1个等级
	local lv=Duel.AnnounceNumber(tp,table.unpack(ct))
	e:SetLabel(lv)
	e:SetLabelObject(g)
end
-- 效果①处理时的适用对象过滤：必须是表侧表示、拥有等级且当前等级不等于宣言等级的怪兽
function c84271823.efilter(c,lv)
	return c:IsFaceup() and c:IsLevelAbove(0) and not c:IsLevel(lv)
end
-- 效果①的效果处理：从记录的怪兽组中筛出可变更等级的怪兽并选出1只（注意：第68行条件写作 if #g>2 而非 #tg>1，同时特召2只连接区怪兽时不会让玩家选择目标，存在额外逻辑瑕疵），赋予其直到回合结束时变为宣言等级的效果
function c84271823.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lv=e:GetLabel()
	local g=e:GetLabelObject()
	local tg=g:Filter(c84271823.efilter,nil,lv)
	local tc=tg:GetFirst()
	if #g>2 then
		-- 向自己玩家发送提示：请选择效果的对象
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		tc=tg:Select(tp,1,1,nil):GetFirst()
	end
	g:DeleteGroup()
	if tc then
		-- 那只怪兽直到回合结束时变成宣言的等级。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 效果②的己方目标过滤：表侧表示且拥有等级，并且对方场上存在相同等级且可成为效果对象的表侧表示怪兽
function c84271823.tgfilter1(c,e,tp)
	return c:IsFaceup() and c:IsLevelAbove(0)
		-- 检查对方怪兽区域是否存在至少1只等级相同且可成为效果对象的表侧表示怪兽
		and Duel.IsExistingMatchingCard(c84271823.tgfilter2,tp,0,LOCATION_MZONE,1,nil,e,c:GetLevel())
end
-- 效果②的对方目标过滤：表侧表示、拥有等级、等级等于传入值lv且可以成为当前效果的对象
function c84271823.tgfilter2(c,e,lv)
	return c:IsFaceup() and c:IsLevelAbove(0) and c:IsLevel(lv) and c:IsCanBeEffectTarget(e)
end
-- 效果②的发动校验与取对象处理：不支持外部转对象，依次选择自己和对方场上相同等级的怪兽各1只作为对象并登记破坏操作信息
function c84271823.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动前提检查：自己怪兽区域存在至少1只满足tgfilter1（对方场上有同等级怪兽）的可选对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c84271823.tgfilter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从己方怪兽区域选择1只满足tgfilter1的怪兽并设为效果对象
	local g1=Duel.SelectTarget(tp,c84271823.tgfilter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从对方怪兽区域选择1只与g1等级相同的表侧表示怪兽并设为效果对象
	local g2=Duel.SelectTarget(tp,c84271823.tgfilter2,tp,0,LOCATION_MZONE,1,1,nil,e,g1:GetFirst():GetLevel())
	g1:Merge(g2)
	-- 设置当前连锁的操作信息：预计破坏所选的2张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
end
-- 效果②的效果处理：获取当前连锁的全部对象卡，筛出仍与该效果保持联系的卡后全部破坏
function c84271823.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的全部对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 以效果原因破坏所有仍与该效果保持联系的对象怪兽
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
