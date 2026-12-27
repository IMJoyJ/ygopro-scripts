--Evil★Twin プレゼント
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上有「姬丝基勒」怪兽以及「璃拉」怪兽存在的场合，可以从以下效果选择1个发动。
-- ●以自己场上1只「姬丝基勒」怪兽或者「璃拉」怪兽和对方场上1只表侧表示怪兽为对象才能发动。那2只怪兽的控制权交换。
-- ●以对方场上盖放的1张魔法·陷阱卡为对象才能发动。那张卡回到持有者卡组。
function c60759087.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上有「姬丝基勒」怪兽以及「璃拉」怪兽存在的场合，可以从以下效果选择1个发动。（注：真实缺陷 YGO402，e1 的 SetCategory 仅写了 CATEGORY_CONTROL，漏写了 CATEGORY_TODECK，与第 62 行 SetOperationInfo 和第 77 行 Duel.SendtoDeck 不一致，应改为 CATEGORY_CONTROL+CATEGORY_TODECK）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(60759087,0))  --"交换控制权"
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,60759087+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c60759087.condition)
	e1:SetTarget(c60759087.target)
	e1:SetOperation(c60759087.activate)
	c:RegisterEffect(e1)
end
-- 过滤器：检查怪兽是否表侧表示且卡名含有指定的字段（setcode）
function c60759087.cfilter(c,setcode)
	return c:IsSetCard(setcode) and c:IsFaceup()
end
-- 发动条件：检查自己场上是否同时存在表侧表示的「姬丝基勒」怪兽和「璃拉」怪兽
function c60759087.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在表侧表示的「姬丝基勒」（0x152）怪兽
	return Duel.IsExistingMatchingCard(c60759087.cfilter,tp,LOCATION_MZONE,0,1,nil,0x152)
		-- 并且检查自己怪兽区是否存在表侧表示的「璃拉」（0x153）怪兽
		and Duel.IsExistingMatchingCard(c60759087.cfilter,tp,LOCATION_MZONE,0,1,nil,0x153)
end
-- 选项1己方对象过滤器：检查自己场上表侧表示、可改变控制权的「姬丝基勒」或「璃拉」怪兽，且该卡离开后对应区域仍有可用于改变控制权的空位
function c60759087.tgfilter1a(c)
	local tp=c:GetControler()
	return c:IsSetCard(0x152,0x153)
		and c:IsFaceup() and c:IsAbleToChangeControler()
		-- 检查该怪兽控制者场上在该怪兽离开后是否还有可用于控制权变更的怪兽区空位
		and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0
end
-- 选项1对方对象过滤器：检查对方场上表侧表示且可改变控制权的怪兽，且对方场上在该怪兽离开后仍有可用于改变控制权的空位
function c60759087.tgfilter1b(c)
	local tp=c:GetControler()
	return c:IsFaceup() and c:IsAbleToChangeControler()
		-- 检查该怪兽控制者场上在该怪兽离开后是否还有可用于控制权变更的怪兽区空位
		and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0
end
-- 选项2对象过滤器：检查对方场上里侧表示且可以返回卡组的卡
function c60759087.tgfilter2(c)
	return c:IsFacedown() and c:IsAbleToDeck()
end
-- 目标设置函数（target）；当由其他效果复制发动并校验对象（chkc）时，仅当选择了选项2（label==1）且对象为对方魔陷区里侧可回卡组的卡时才合法
function c60759087.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return e:GetLabel()==1 and c60759087.tgfilter2(chkc)
		and chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(1-tp) end
	-- 检查选项1是否成立：自己怪兽区存在可作为交换对象的「姬丝基勒」或「璃拉」怪兽
	local b1 = Duel.IsExistingTarget(c60759087.tgfilter1a,tp,LOCATION_MZONE,0,1,nil)
		-- 且对方怪兽区存在可作为交换对象的表侧表示怪兽
		and Duel.IsExistingTarget(c60759087.tgfilter1b,tp,0,LOCATION_MZONE,1,nil)
	-- 检查选项2是否成立：对方魔陷区存在盖放且可返回卡组的魔法·陷阱卡
	local b2 = Duel.IsExistingTarget(c60759087.tgfilter2,tp,0,LOCATION_SZONE,1,nil)
	if chk==0 then return b1 or b2 end
	-- 在满足发动条件的选项中让发动玩家选择1个效果（0=交换控制权，1=回到卡组）
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(60759087,0),0},  --"交换控制权"
		{b2,aux.Stringid(60759087,1),1})  --"回到卡组"
	e:SetLabel(op)
	if op==0 then
		-- 向自己提示「请选择要改变控制权的怪兽」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 以自己怪兽区1只满足条件的「姬丝基勒」或「璃拉」怪兽为对象
		local g1=Duel.SelectTarget(tp,c60759087.tgfilter1a,tp,LOCATION_MZONE,0,1,1,nil)
		-- 向自己提示「请选择要改变控制权的怪兽」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 以对方怪兽区1只满足条件的表侧表示怪兽为对象
		local g2=Duel.SelectTarget(tp,c60759087.tgfilter1b,tp,0,LOCATION_MZONE,1,1,nil)
		g1:Merge(g2)
		-- 设置当前连锁的操作信息：对合并后的2只对象怪兽执行改变控制权（CATEGORY_CONTROL）
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g1,2,0,0)
	else
		-- 向自己提示「请选择要返回卡组的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 以对方魔陷区1张盖放且可返回卡组的魔法·陷阱卡为对象
		local g=Duel.SelectTarget(tp,c60759087.tgfilter2,tp,0,LOCATION_SZONE,1,1,nil)
		-- 设置当前连锁的操作信息：对该1张对象卡执行返回卡组（CATEGORY_TODECK）
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	end
end
-- 效果处理函数：读取发动时记录的选项（label），分别执行交换2只对象怪兽的控制权或将1张对象盖放魔陷回到持有者卡组并洗牌
function c60759087.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 then
		-- 获取当前连锁的所有对象卡片组（选项1中的2只怪兽）
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
		local a=g:GetFirst()
		local b=g:GetNext()
		if a:IsRelateToEffect(e) and b:IsRelateToEffect(e) then
			-- 将那2只对象怪兽的控制权进行交换
			Duel.SwapControl(a,b)
		end
	else
		-- 获取当前连锁的唯一对象卡（选项2中的盖放魔陷）
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 将对象盖放魔陷回到持有者卡组并洗牌（真实缺陷 YGO402：e1 的 SetCategory 仅声明了 CATEGORY_CONTROL，未包含 CATEGORY_TODECK；虽然 target 分支 1 调用了 SetOperationInfo 声明 CATEGORY_TODECK，但依赖 GetCategory()/IsHasCategory(CATEGORY_TODECK) 的判定会漏认该卡的回卡组分类。正确写法应为 e1:SetCategory(CATEGORY_CONTROL+CATEGORY_TODECK)）
			Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
