--火器の祝台
-- 效果：
-- 这张卡发动的场合，给这张卡放置5个祝台指示物来发动。
-- ①：因魔法·陷阱卡的效果，从额外卡组有怪兽特殊召唤的场合或者从卡组有卡被送去墓地的场合发动。这张卡1个祝台指示物取除。那之后，这张卡的祝台指示物数量是0的场合，这张卡破坏，自己回复4000基本分。那之后，从自己的卡组·墓地把1张「祝台」陷阱卡在自己场上盖放。那之后，自己卡组的数量是1张以下的场合，自己决斗胜利。
local s,id,o=GetID()
-- 注册火器的祝台许可指示物0x6d、发动效果e1（发动时放置5个指示物）、仅限连锁中允许放指示物的e2、以及监听从额外特召的e3与克隆后监听从卡组送墓的e4。（注：e3第23行错将CATEGORY_SSET混入SetCode，且未设置SetCategory）
function s.initial_effect(c)
	c:EnableCounterPermit(0x6d)
	-- 这张卡发动的场合，给这张卡放置5个祝台指示物来发动。（注：按官方FAQ，放置5个指示物不作为效果处理，在表侧发动时立即放置，脚本在target中AddCounter符合规则）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	c:RegisterEffect(e1)
	-- 给这张卡注册不可复制且不可被无效的EFFECT_COUNTER_PERMIT效果，限定仅当其在魔陷区且处于连锁中(STATUS_CHAINING)时才允许放置祝台指示物0x6d。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_COUNTER_PERMIT+0x6d)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCondition(s.ctpermit)
	c:RegisterEffect(e2)
	-- ①：因魔法·陷阱卡的效果，从额外卡组有怪兽特殊召唤的场合……发动。（注：第23行SetCode误混入CATEGORY_SSET，且e3/e4均缺少SetCategory(CATEGORY_DESTROY+CATEGORY_RECOVER+CATEGORY_SSET)）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"取除指示物"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	-- 【真实缺陷/YGO101】Effect.SetCode误将Category常量CATEGORY_SSET(0x200000000，effect.h:270)加进事件码EVENT_SPSUMMON_SUCCESS。ocgcore(libeffect.cpp:127)执行uint32_t截断时会静默丢弃高32位0x200000000，使实际事件码侥幸仍为1102(EVENT_SPSUMMON_SUCCESS)，掩盖了错域笔误，同时导致e3(及克隆的e4)完全缺失SetCategory(CATEGORY_DESTROY+CATEGORY_RECOVER+CATEGORY_SSET)（对应第71行两处YGO402警告）。应改为e3:SetCode(EVENT_SPSUMMON_SUCCESS)并补充e3:SetCategory(CATEGORY_DESTROY+CATEGORY_RECOVER+CATEGORY_SSET)。
	e3:SetCode(EVENT_SPSUMMON_SUCCESS+CATEGORY_SSET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.ccon1)
	e3:SetCost(s.ccost)
	e3:SetOperation(s.cop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(s.ccon2)
	c:RegisterEffect(e4)
end
s.mentioned_counter={
	[0x6d]=true,
}
-- 发动时的目标检查与处理：检查能否给这张卡放置5个祝台指示物0x6d；确认可发动时立即放置5个指示物（不作为效果处理）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查己方能否向这张卡放置5个祝台指示物(0x6d)。
	if chk==0 then return Duel.IsCanAddCounter(tp,0x6d,5,c) end
	c:AddCounter(0x6d,5)
end
-- 判断当前这张卡是否位于魔陷区且正在连锁串中(STATUS_CHAINING)。
function s.ctpermit(e)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_SZONE) and c:IsStatus(STATUS_CHAINING)
end
-- 筛选从指定位置(额外卡组)特殊召唤，且具备“因效果特殊召唤”(SUMMON_INFO_REASON_EFFECT)信息的怪兽。
function s.cfilter1(c,loc)
	return c:IsPreviousLocation(loc) and c:GetSpecialSummonInfo(SUMMON_INFO_REASON_EFFECT)
end
-- 筛选此前位于指定位置(卡组)，且因效果原因(REASON_EFFECT)被送去墓地的卡。
function s.cfilter2(c,loc)
	return c:IsPreviousLocation(loc) and c:IsReason(REASON_EFFECT)
end
-- 检查e3发动条件：触发事件必须由魔法或陷阱卡的效果引起，且eg中存在从额外卡组因效果特召的怪兽。
function s.ccon1(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsActiveType(TYPE_TRAP+TYPE_SPELL)
		and eg:IsExists(s.cfilter1,1,nil,LOCATION_EXTRA)
end
-- 检查e4发动条件：触发事件必须由魔法或陷阱卡的效果引起，且eg中存在从卡组因效果送去墓地的卡。
function s.ccon2(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsActiveType(TYPE_TRAP+TYPE_SPELL)
		and eg:IsExists(s.cfilter2,1,nil,LOCATION_DECK)
end
-- 通过玩家标识效果(RESET_CHAIN)保证同一连锁内若同时满足多次触发条件，①效果只发动1次。
function s.ccost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本连锁内是否尚未登记id标识效果。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	-- 给己方玩家注册持续到当前连锁结束的id标识效果。
	Duel.RegisterFlagEffect(tp,id,RESET_CHAIN,0,1)
end
-- 筛选可从卡组或墓地盖放的「祝台」(0x1bd)陷阱卡。
function s.setfilter(c)
	return c:IsSetCard(0x1bd) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ①效果处理：取除1个祝台指示物；若归零则依次分段处理破坏自身与回复4000LP、从卡组/墓地盖放1张「祝台」陷阱卡、若自己卡组剩1张以下则决斗胜利。（注：e3/e4未设置CATEGORY_DESTROY/CATEGORY_RECOVER/CATEGORY_SSET，与本函数操作不匹配）
function s.cop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:RemoveCounter(tp,0x6d,1,REASON_EFFECT) and c:GetCounter(0x6d)==0 then
		-- 插入效果中断，使取除指示物与后续的破坏、回复处理视为不同时进行（符合官方FAQ）。
		Duel.BreakEffect()
		-- 破坏自身并回复4000基本分（两者同时处理，按&&逻辑若破坏成功且实际回复大于0则继续）。【真实缺陷/YGO402】发动型效果e3(及Clone出的e4)在此调用了Duel.Destroy和Duel.Recover，但未设置SetCategory，缺少CATEGORY_DESTROY与CATEGORY_RECOVER(及第76行SSet对应的CATEGORY_SSET)，影响星尘龙等依赖Category的连锁判定。
		if Duel.Destroy(c,REASON_EFFECT)~=0 and Duel.Recover(tp,4000,REASON_EFFECT)~=0 then
			-- 向己方客户端发送“请选择要盖放的卡”的选择提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			-- 让己方从卡组或墓地选择1张不受王家长眠之谷影响的「祝台」陷阱卡。
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
			if g:GetCount()>0 then
				-- 插入效果中断，使回复LP与盖放陷阱卡视为不同时处理（符合官方FAQ）。
				Duel.BreakEffect()
				-- 将所选陷阱卡盖放到己方场上，若盖放成功且自己卡组数量在1张以下则进入胜利分支。
				if Duel.SSet(tp,g:GetFirst())>0 and Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_DECK,0,nil)<=1 then
					-- 插入效果中断，使盖放陷阱卡与判定决斗胜利视为不同时处理。
					Duel.BreakEffect()
					-- 令己方以特殊胜利原因0x23赢得本场决斗。
					Duel.Win(tp,0x23)
				end
			end
		end
	end
end
