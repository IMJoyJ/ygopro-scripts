--リセの蟲惑魔
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡只要在怪兽区域存在，不受「洞」通常陷阱卡以及「落穴」通常陷阱卡的效果影响。
-- ②：把这张卡解放才能发动。从自己的卡组以及墓地各选1张「洞」通常陷阱卡或者「落穴」通常陷阱卡在自己场上盖放（同名卡最多1张）。这个效果盖放的卡从场上离开的场合除外。
function c88078306.initial_effect(c)
	-- ①：这张卡只要在怪兽区域存在，不受「洞」通常陷阱卡以及「落穴」通常陷阱卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c88078306.efilter)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把这张卡解放才能发动。从自己的卡组以及墓地各选1张「洞」通常陷阱卡或者「落穴」通常陷阱卡在自己场上盖放（同名卡最多1张）。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_LEAVE_GRAVE+CATEGORY_SSET)
	e2:SetDescription(aux.Stringid(88078306,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,88078306)
	e2:SetCost(c88078306.setcost)
	e2:SetTarget(c88078306.settg)
	e2:SetOperation(c88078306.setop)
	c:RegisterEffect(e2)
end
-- ①效果免疫过滤函数：判定对方发动的效果卡是否为卡名含「落穴」(0x4c)或「洞」(0x89)的通常陷阱卡。
function c88078306.efilter(e,te)
	local c=te:GetHandler()
	return c:GetType()==TYPE_TRAP and c:IsSetCard(0x4c,0x89)
end
-- ②效果盖放过滤函数：筛选卡名含「落穴」(0x4c)或「洞」(0x89)、类型为通常陷阱卡且可以盖放的卡。
function c88078306.setfilter(c)
	return c:IsSetCard(0x4c,0x89) and c:GetType()==TYPE_TRAP and c:IsSSetable()
end
-- 选卡组约束函数：确保选出的2张卡来自不同区域（卡组和墓地各1张）且卡名互不相同。
function c88078306.fselect(g)
	-- 通过GetClassCount(Card.GetLocation)==g:GetCount()限制每张卡位置不同，配合aux.dncheck(g)限制卡名不同。
	return g:GetClassCount(Card.GetLocation)==g:GetCount() and aux.dncheck(g)
end
-- ②效果的Cost回调：检查这张卡能否解放，并在发动时将其解放作为代价。
function c88078306.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡自身以代价原因（REASON_COST）解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- ②效果的Target回调：检测自己魔陷区至少有2个空位，且卡组与墓地中能选出满足不同区域且不同卡名条件的2张「洞」或「落穴」通常陷阱卡。
function c88078306.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 从自己卡组和墓地中检索满足setfilter条件的候选陷阱卡组g。
	local g=Duel.GetMatchingGroup(c88078306.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	-- 确认魔陷区空位至少为2，且候选组g存在满足fselect的2张卡组合。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>=2 and g:CheckSubGroup(c88078306.fselect,2,2) end
	-- 【真实缺陷 / YGO384】本行登记CATEGORY_LEAVE_GRAVE操作信息时第6参数误写为0，而非LOCATION_GRAVE。实际影响：王家长眠之谷（c47355498）读取CATEGORY_LEAVE_GRAVE时严格校验第6参数是否等于LOCATION_GRAVE，传0导致王谷无法通过OperationInfo识别此效果涉及离开墓地（该SetOperationInfo成为死代码，仅依赖处理时aux.NecroValleyFilter兜底）。正确写法：Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- ②效果的Operation回调：确认魔陷区空位充足后从卡组与墓地各选1张卡名不同的目标通常陷阱卡盖放（受王谷过滤），并为盖放的卡附加离场时除外的效果。
function c88078306.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若自己魔陷区可用空位不足2格则直接终止效果。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<2 then return end
	-- 用aux.NecroValleyFilter包裹setfilter，从自己卡组与墓地获取当前可操作的候选陷阱卡组。
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c88078306.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	-- 提示玩家选择要盖放的陷阱卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	local sg=g:SelectSubGroup(tp,c88078306.fselect,false,2,2)
	if sg and #sg==2 then
		-- 将选出的2张卡盖放到自己场上，若盖放失败（返回0）则不执行后续附加离场除外效果。
		if Duel.SSet(tp,sg)==0 then return end
		local tc=sg:GetFirst()
		while tc do
			-- 这个效果盖放的卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(LOCATION_REMOVED)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			tc:RegisterEffect(e1)
			tc=sg:GetNext()
		end
	end
end
