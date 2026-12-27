--進化の特異点
-- 效果：
-- ①：以自己墓地1只「进化虫」怪兽和1只「进化龙」怪兽为对象才能发动。从额外卡组把1只「进化帝」超量怪兽特殊召唤，把作为对象的怪兽作为那只超量怪兽的超量素材。
function c74100225.initial_effect(c)
	-- ①：以自己墓地1只「进化虫」怪兽和1只「进化龙」怪兽为对象才能发动。从额外卡组把1只「进化帝」超量怪兽特殊召唤，把作为对象的怪兽作为那只超量怪兽的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c74100225.target)
	e1:SetOperation(c74100225.activate)
	c:RegisterEffect(e1)
end
-- 墓地对象过滤函数：要求属于指定字段（0x304e「进化虫」或0x604e「进化龙」）、为怪兽卡且可以作为超量素材。
function c74100225.filter(c,cat)
	return c:IsSetCard(cat) and c:IsType(TYPE_MONSTER) and c:IsCanOverlay()
end
-- 额外卡组特召过滤函数：要求属于「进化帝」字段（0x504e）、为超量怪兽、可被本效果特召且存在可用额外特召格子。
function c74100225.spfilter(c,e,tp)
	-- 同时校验「进化帝」字段、超量怪兽类型、可特殊召唤性以及额外卡组怪兽特殊召唤位置（GetLocationCountFromEx>0）。
	return c:IsSetCard(0x504e) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 目标函数：检查墓地同时存在可作素材的「进化虫」与「进化龙」怪兽及额外卡组可特召的「进化帝」超量怪兽，分别取1只为对象。[诊断 YGO304] 本函数声明了chkc参数且e1带EFFECT_FLAG_CARD_TARGET，但缺少`if chkc then ... end`分支；据ocgcore的field::check_chain_target实现，若外部调用Duel.CheckChainTarget(ev,c)时会以chk=0、chkc=c进入本函数并误落入if chk==0分支而未校验chkc本身。因本卡为固定双对象（1只「进化虫」+1只「进化龙」），一般不被单对象转移效果选中，但按引擎规范建议显式加上`if chkc then return false end`。
function c74100225.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 发动条件检查：自己墓地至少存在1只可成为对象并作超量素材的「进化虫」怪兽（0x304e）。
	if chk==0 then return Duel.IsExistingTarget(c74100225.filter,tp,LOCATION_GRAVE,0,1,nil,0x304e)
		-- 并且自己墓地至少存在1只可成为对象并作超量素材的「进化龙」怪兽（0x604e）。
		and Duel.IsExistingTarget(c74100225.filter,tp,LOCATION_GRAVE,0,1,nil,0x604e)
		-- 并且额外卡组至少存在1只可特殊召唤且有可用格子的「进化帝」超量怪兽。
		and Duel.IsExistingMatchingCard(c74100225.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 向发动玩家发送选择要作为超量素材的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 从自己墓地选择1只符合条件的「进化虫」怪兽作为超量素材对象。
	local g1=Duel.SelectTarget(tp,c74100225.filter,tp,LOCATION_GRAVE,0,1,1,nil,0x304e)
	-- 向发动玩家发送选择要作为超量素材的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 从自己墓地选择1只符合条件的「进化龙」怪兽作为超量素材对象。
	local g2=Duel.SelectTarget(tp,c74100225.filter,tp,LOCATION_GRAVE,0,1,1,nil,0x604e)
	g1:Merge(g2)
	-- 登记涉及墓地的操作信息（g1已合并g2，共2只对象怪兽将离开墓地）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g1,2,0,0)
	-- 登记从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：从额外卡组选1只「进化帝」超量怪兽特殊召唤，成功后将仍与本连锁相关的对象怪兽叠放为其超量素材。
function c74100225.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择要特殊召唤的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从额外卡组选择1只符合条件的「进化帝」超量怪兽。
	local sg=Duel.SelectMatchingCard(tp,c74100225.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local sc=sg:GetFirst()
	-- 若选中了「进化帝」超量怪兽且将其以表侧表示特殊召唤成功。
	if sc and Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 获取发动时指定的对象中目前仍与本连锁相关的卡片组（最多2只）。
		local mg=Duel.GetTargetsRelateToChain()
		if #mg>0 then
			-- 将仍相关的对象怪兽作为叠放卡叠放到刚特殊召唤的「进化帝」超量怪兽下方作为超量素材。
			Duel.Overlay(sc,mg)
		end
	end
end
