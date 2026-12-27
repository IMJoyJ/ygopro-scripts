--巨竜の羽ばたき
-- 效果：
-- ①：选自己场上1只5星以上的龙族怪兽回到持有者手卡，场上的魔法·陷阱卡全部破坏。
function c28596933.initial_effect(c)
	-- ①：选自己场上1只5星以上的龙族怪兽回到持有者手卡，场上的魔法·陷阱卡全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c28596933.target)
	e1:SetOperation(c28596933.activate)
	c:RegisterEffect(e1)
end
-- 定义返回手卡怪兽的过滤条件：表侧表示、龙族、等级5星以上且可以返回手卡
function c28596933.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsLevelAbove(5) and c:IsAbleToHand()
end
-- 定义破坏目标过滤条件：魔法卡或陷阱卡
function c28596933.dfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 目标函数：确认自己怪兽区有满足filter条件的龙族怪兽，且除这张卡自身外场上存在至少1张魔法·陷阱卡
function c28596933.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否存在至少1只5星以上的表侧表示龙族怪兽且可回手
	if chk==0 then return Duel.IsExistingMatchingCard(c28596933.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查除这张卡本身外，双方场上是否存在至少1张魔法·陷阱卡
		and Duel.IsExistingMatchingCard(c28596933.dfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 获取除这张卡本身外双方场上所有的魔法·陷阱卡组sg
	local sg=Duel.GetMatchingGroup(c28596933.dfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
	-- 设置操作信息：预计从自己怪兽区将1只怪兽返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_MZONE)
	-- 设置操作信息：预计破坏场上所有的魔法·陷阱卡sg
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 处理函数：让玩家选1只满足条件的龙族怪兽返回持有者手卡，若成功回到手卡，则将场上其余所有魔法·陷阱卡全部破坏
function c28596933.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要返回手卡的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家tp从自己怪兽区选择1只满足filter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c28596933.filter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	-- [确认缺陷/YGO402] 若选中怪兽tc存在且成功返回持有者手卡，则继续破坏魔陷；虽然target中第23行已设置了CATEGORY_TOHAND的SetOperationInfo，但第6行e1:SetCategory仅设置了CATEGORY_DESTROY，漏掉了CATEGORY_TOHAND，可能导致依赖Effect.IsHasCategory的效果判定或AI识别无法识别该效果包含返回手卡分类，正确写法应改为e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND)
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_HAND) then
		-- 获取除仍与效果有联系的这张卡自身外，双方场上所有的魔法·陷阱卡组sg
		local sg=Duel.GetMatchingGroup(c28596933.dfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
		-- 以效果原因破坏sg中的全部魔法·陷阱卡
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
