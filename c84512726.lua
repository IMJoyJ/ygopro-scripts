--セネトの啓示者－ネフェルタリ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。选自己的手卡·卡组·场上（表侧表示）·墓地最多2张通常怪兽卡，给双方确认。那之后，那个数量的「塞尼特」魔法卡从卡组到自己场上盖放。
-- ②：对方回合，把墓地的这张卡除外才能发动。从自己墓地把1只通常怪兽当作装备魔法卡使用给自己场上1只仪式怪兽装备。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤/特召时送墓盖放「塞尼特」魔法的①效果（克隆e2覆盖特召），以及对方回合墓地除外装备通常怪兽的②效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。选自己的手卡·卡组·场上（表侧表示）·墓地最多2张通常怪兽卡，给双方确认。那之后，那个数量的「塞尼特」魔法卡从卡组到自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.setcost)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：对方回合，把墓地的这张卡除外才能发动。从自己墓地把1只通常怪兽当作装备魔法卡使用给自己场上1只仪式怪兽装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"状态"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.eqcon)
	-- 效果②的发动代价：将墓地的这张卡除外
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
end
-- 效果①的发动代价：校验并将这张卡从场上送去墓地
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将这张卡作为发动代价送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 待确认卡片过滤：必须是表侧（含非公开区域）的通常怪兽卡
function s.chkfilter(c)
	return c:IsFaceupEx() and c:IsAllCardTypes(TYPE_NORMAL+TYPE_MONSTER)
end
-- 待盖放卡片过滤：必须是卡名含有「塞尼特」、类型为魔法且可以盖放的卡
function s.setfilter(c)
	return c:IsSetCard(0x1eb) and c:IsSSetable() and c:IsType(TYPE_SPELL)
end
-- 效果①的发动校验：检查手卡·卡组·场上·墓地存在可确认的通常怪兽，且卡组存在可盖放的「塞尼特」魔法卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：自己手卡·墓地·场上·卡组中存在至少1张满足chkfilter的通常怪兽卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,1,nil)
		-- 检查自己卡组中是否存在至少1张满足setfilter的可盖放「塞尼特」魔法卡
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- 盖放组合校验函数：保证非场地魔法数量不超过可用魔陷格（无场地可选时），且场地魔法最多选1张
function s.gcheck(g,ft,res)
	-- 校验非场地魔法的数量是否在可用魔陷格上限之内（若res为true则允许按ft全额占用非场地格）
	return (g:FilterCount(aux.NOT(Card.IsType),nil,TYPE_FIELD)<=ft-1 or res)
		and g:FilterCount(Card.IsType,nil,TYPE_FIELD)<=1
end
-- 效果①的效果处理：计算可盖放数量上限并让玩家从手卡·卡组·场上·墓地选最多2张通常怪兽确认（手卡确认后洗切），再从卡组选相同数量的「塞尼特」魔法卡盖放
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取卡组中所有满足setfilter的可盖放「塞尼特」魔法卡组
	local g=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_DECK,0,nil)
	if g:GetCount()==0 then return end
	-- 获取自己魔陷区域的可用空位数（场地魔法另在下方判断）
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft>=2 then ft=2 end
	local res=true
	if g:IsExists(Card.IsType,1,nil,TYPE_FIELD) and ft<2 then
		ft=ft+1
		res=false
	end
	-- 获取自己手卡·墓地·场上·卡组中所有满足chkfilter的可确认通常怪兽卡组
	local cg=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,nil)
	local dt=g:GetCount()
	-- 若卡组中仅剩场地魔法（没有非场地魔法），则本次最多只能盖放1张
	if dt>1 and not g:IsExists(aux.NOT(Card.IsType),1,nil,TYPE_FIELD) then dt=1 end
	local ct=math.min(ft,dt,cg:GetCount())
	if ct==0 then return end
	-- 向自己玩家发送提示：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	local rg=cg:Select(tp,1,ct,nil)
	if rg:GetCount()>0 then
		local hg=rg:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_DECK)
		local og=rg-hg
		-- 向对方玩家展示确认所选的手卡及卡组中的通常怪兽
		Duel.ConfirmCards(1-tp,hg)
		-- 为所选的场上及墓地的通常怪兽显示提示选择动画
		Duel.HintSelection(og)
		if hg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)>0 then
			-- 若确认了手卡中的通常怪兽，则手动洗切自己的手卡
			Duel.ShuffleHand(tp)
		end
		if g:GetCount()>0 then
			-- 向自己玩家发送提示：请选择要盖放的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			local sg=g:SelectSubGroup(tp,s.gcheck,false,rg:GetCount(),rg:GetCount(),ft,res)
			-- 【脚本缺陷/YGO308】前一行 g:SelectSubGroup 在无合法组合或取消时可能返回 nil，此处未判空直接调用 sg:GetCount() 会触发 nil 索引运行时报错。应改为 if sg and sg:GetCount()>0 then（或 if sg then）。
			if sg:GetCount()>0 then
				-- 将所选的「塞尼特」魔法卡盖放到自己场上
				Duel.SSet(tp,sg)
			end
		end
	end
end
-- 效果②的发动条件：必须是对方回合
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家不是自己（即对方回合）
	return Duel.GetTurnPlayer()~=tp
end
-- 墓地装备怪兽过滤：通常怪兽、满足唯一性且未受禁止令影响，同时自己怪兽区存在可装备的仪式怪兽
function s.eqfilter(c,tp)
	return  c:IsType(TYPE_NORMAL) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
		-- 检查自己怪兽区域是否存在至少1只满足eqtgfilter的表侧表示仪式怪兽
		and Duel.IsExistingMatchingCard(s.eqtgfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 装备目标过滤：表侧表示的仪式怪兽
function s.eqtgfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_RITUAL)
end
-- 效果②的发动校验：检查自己魔陷区空位及墓地是否存在合法的通常怪兽与场上的仪式怪兽目标
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：自己魔陷区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只满足eqfilter的通常怪兽
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	-- 【脚本缺陷/YGO384】Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0) 第6个参数 target_param 误写为 0 而非 LOCATION_GRAVE。王家长眠之谷（c47355498）等读取 CATEGORY_LEAVE_GRAVE 时严格校验第6参数 == LOCATION_GRAVE，导致此条操作信息在发动阶段判定时形同死代码（效果处理阶段仍通过 aux.NecroValleyFilter 保护）。应将第6参数改为 LOCATION_GRAVE。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 效果②的效果处理：确认魔陷区仍有空位后，从自己墓地选1只不受王谷影响的通常怪兽，再选自己场上1只表侧仪式怪兽将其当作装备卡装备并赋予装备限制
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔陷区域是否仍有空位
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向自己玩家发送提示：请选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让自己从自己墓地选择1只符合eqfilter且不受王家长眠之谷影响的通常怪兽
		local ec=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
		if ec then
			-- 向自己玩家发送提示：请选择要装备的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让自己从自己怪兽区域选择1只表侧表示的仪式怪兽作为装备对象
			local tc=Duel.SelectMatchingCard(tp,s.eqtgfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
			-- 将墓地通常怪兽ec作为装备魔法卡装备给仪式怪兽tc，失败则终止处理
			if not Duel.Equip(tp,ec,tc) then return end
			-- 当作装备魔法卡使用给自己场上1只仪式怪兽装备。（赋予仅限装备给目标仪式怪兽tc的装备限制效果）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(s.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
		end
	end
end
-- 装备限制函数：仅允许装备给LabelObject所记录的目标仪式怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
