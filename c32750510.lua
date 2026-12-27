--アイス・ブリザード・マスター
-- 效果：
-- 这张卡可以把自己场上2只水属性怪兽解放，从手卡特殊召唤。1回合1次，可以选择场上表侧表示存在的1只怪兽放置1个冰指示物。此外，可以通过把这张卡解放，有冰指示物放置的怪兽全部破坏。
function c32750510.initial_effect(c)
	-- 这张卡可以把自己场上2只水属性怪兽解放，从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c32750510.spcon)
	e1:SetTarget(c32750510.sptg)
	e1:SetOperation(c32750510.spop)
	c:RegisterEffect(e1)
	-- 1回合1次，可以选择场上表侧表示存在的1只怪兽放置1个冰指示物。（脚本缺陷/YGO304：if chkc分支缺少chkc:IsLocation(LOCATION_MZONE)，见id=15）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(32750510,0))  --"放置「冰指示物」"
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c32750510.target)
	e2:SetOperation(c32750510.operation)
	c:RegisterEffect(e2)
	-- 此外，可以通过把这张卡解放，有冰指示物放置的怪兽全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(32750510,1))  --"放置有「冰指示物」的怪兽全部破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c32750510.descost)
	e3:SetTarget(c32750510.destg)
	e3:SetOperation(c32750510.desop)
	c:RegisterEffect(e3)
end
c32750510.mentioned_counter={
	[0x1015]=true,
}
-- 筛选可作为特召手续解放的水属性怪兽（自己怪兽可为里侧，对方怪兽仅限表侧）
function c32750510.rfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_WATER) and (c:IsControler(tp) or c:IsFaceup())
end
-- 固有特召手续的条件检查函数：检查场上是否有可解放且解放后有空位的2只水属性怪兽
function c32750510.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己可用于特召手续解放的怪兽组并筛选出符合rfilter的卡
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c32750510.rfilter,nil,tp)
	-- 使用aux.mzctcheckrel检查是否存在2只符合条件且解放后自己怪兽区仍有空位的怪兽组合
	return rg:CheckSubGroup(aux.mzctcheckrel,2,2,tp,REASON_SPSUMMON)
end
-- 固有特召手续的选择函数：让玩家选择2只符合条件的水属性怪兽并暂存到e:SetLabelObject
function c32750510.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己可用于特召手续解放的怪兽组并筛选出符合rfilter的卡
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c32750510.rfilter,nil,tp)
	-- 向自己弹出提示「请选择要解放的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从rg中选出2只满足aux.mzctcheckrel条件的怪兽（可取消）
	local sg=rg:SelectSubGroup(tp,aux.mzctcheckrel,true,2,2,tp,REASON_SPSUMMON)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 固有特召手续的执行函数：解放暂存的2只怪兽并释放卡片组内存
function c32750510.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将暂存在LabelObject中的2只怪兽以特殊召唤手续（REASON_SPSUMMON）解放
	Duel.Release(g,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- ②效果（放置冰指示物）的目标校验与选择函数（脚本缺陷/YGO304：if chkc分支缺少怪兽区位置限定，见id=15）
function c32750510.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验`if chkc then`仅检查了chkc:IsCanAddCounter(0x1015,1)，未限定chkc:IsLocation(LOCATION_MZONE)，与同函数Duel.IsExistingTarget/Duel.SelectTarget限定的LOCATION_MZONE不一致；经核实ocgcore的card.cpp第2399行card::is_can_add_counter，冰指示物0x1015带有COUNTER_WITHOUT_PERMIT标志（0x1000），在loc=0时仅校验LOCATION_ONFIELD且POS_FACEUP而不区分怪兽区与魔陷区，因此暗迁士等转对象效果可能非法将对象转移至场上表侧表示的魔法·陷阱卡（如灵摆刻度等）；正确写法应为`if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsCanAddCounter(0x1015,1) end`
	if chkc then return chkc:IsCanAddCounter(0x1015,1) end
	-- 检查双方怪兽区是否存在至少1只可放置1个冰指示物（0x1015）的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,0x1015,1) end
	-- 向自己弹出提示「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在双方怪兽区选择1只可放置冰指示物的表侧怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,0x1015,1)
	-- 设置操作信息：预计放置1个指示物（CATEGORY_COUNTER）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- ②效果的处理函数：若对象怪兽仍关联且可放置指示物，则放置1个冰指示物
function c32750510.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1015,1) then
		tc:AddCounter(0x1015,1)
	end
end
-- ③效果的发动代价函数：检查并将本卡自身解放
function c32750510.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将本卡自身作为发动代价（REASON_COST）解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 筛选场上放置有至少1个冰指示物（0x1015）的怪兽
function c32750510.desfilter(c)
	return c:GetCounter(0x1015)~=0
end
-- ③效果的目标校验函数：检查双方怪兽区是否存在其他放置有冰指示物的怪兽并登记破坏信息
function c32750510.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区（排除本卡自身）是否存在至少1只放置有冰指示物的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c32750510.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 获取双方怪兽区（排除本卡自身）所有放置有冰指示物的怪兽组g
	local g=Duel.GetMatchingGroup(c32750510.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
	-- 设置操作信息：预计破坏卡片组g中的所有怪兽（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ③效果的处理函数：破坏双方怪兽区所有放置有冰指示物的怪兽
function c32750510.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区（若本卡仍与效果关联则排除本卡）所有放置有冰指示物的怪兽组g
	local g=Duel.GetMatchingGroup(c32750510.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,aux.ExceptThisCard(e))
	-- 将卡片组g中的所有怪兽以效果（REASON_EFFECT）全部破坏
	Duel.Destroy(g,REASON_EFFECT)
end
