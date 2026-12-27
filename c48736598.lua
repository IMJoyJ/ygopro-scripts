--コードブレイカー・ウイルスバーサーカー
-- 效果：
-- 包含「代码破坏者」怪兽的怪兽2只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤成功时，这张卡是互相连接状态的场合才能发动。从自己的手卡·墓地选最多2只「代码破坏者」怪兽在作为连接怪兽所连接区的自己·对方场上特殊召唤。
-- ②：自己主要阶段才能发动。选最多有自己·对方场上的连接状态的「代码破坏者」怪兽数量的对方场上的魔法·陷阱卡破坏。
function c48736598.initial_effect(c)
	c:EnableReviveLimit()
	-- 指定连接召唤素材：包含「代码破坏者」怪兽的怪兽2~3只（2只以上）
	aux.AddLinkProcedure(c,nil,2,3,c48736598.lcheck)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤成功时，这张卡是互相连接状态的场合才能发动。从自己的手卡·墓地选最多2只「代码破坏者」怪兽在作为连接怪兽所连接区的自己·对方场上特殊召唤。【真实缺陷/YGO366】：第16行误将发动条件函数 c48736598.spcon 传给了 e1:SetCost 而不是 e1:SetCondition！实际影响：效果缺乏合法的 condition 检查且将纯条件回调误注册为 cost（ocgcore 会将其当作代价函数在发动校验与支付阶段调用），在涉及免代价效果或条件判定时会出现严重错位。正确思路：改为 e1:SetCondition(c48736598.spcon)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48736598,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,48736598)
	-- 【真实缺陷/YGO366】：此处误将 SetCondition 写成了 SetCost！c48736598.spcon 仅返回自身是否处于互相连接状态，无 chk 参数且无任何代价支付行为。实际影响：发动条件被错误当作代价处理，效果本身缺失 Condition 判定，会在只检查条件或跳过代价的场景下导致规则错误。正确思路：将本行改为 e1:SetCondition(c48736598.spcon)。
	e1:SetCost(c48736598.spcon)
	e1:SetTarget(c48736598.sptg)
	e1:SetOperation(c48736598.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己主要阶段才能发动。选最多有自己·对方场上的连接状态的「代码破坏者」怪兽数量的对方场上的魔法·陷阱卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48736598,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,48736599)
	e2:SetTarget(c48736598.destg)
	e2:SetOperation(c48736598.desop)
	c:RegisterEffect(e2)
end
-- 连接素材组校验函数：确保素材中至少包含1只「代码破坏者」(0x13c)怪兽
function c48736598.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x13c)
end
-- 效果①的发动条件函数：检查自身是否处于互相连接状态（脚本第16行误将其注册给了 SetCost 而非 SetCondition）
function c48736598.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetMutualLinkedGroupCount()>0
end
-- 特殊召唤过滤器：筛选「代码破坏者」怪兽中能在双方任一方场上的连接区被特殊召唤的怪兽
function c48736598.spfilter(c,e,tp)
	if not c:IsSetCard(0x13c) then return false end
	local ok=false
	for p=0,1 do
		-- 获取玩家 p 场上属于连接区的可用区域位掩码
		local zone=Duel.GetLinkedZone(p)&0xff
		-- 检查玩家 p 场上指定连接区内是否还有可供特殊召唤的空怪兽格
		ok=ok or (Duel.GetLocationCount(p,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,p,zone))
	end
	return ok
end
-- 效果①的目标函数：检查自身是否仍与效果关联且手卡·墓地存在可特殊召唤的「代码破坏者」怪兽
function c48736598.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsRelateToEffect(e)
		-- 检查自己手卡或墓地是否存在至少1只满足 spfilter 条件的「代码破坏者」怪兽
		and Duel.IsExistingMatchingCard(c48736598.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：从自己手卡·墓地特殊召唤怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果①的处理函数：计算双方连接区空格数及青眼精灵龙限制，选1~2只「代码破坏者」怪兽并逐一选择连接区位置特殊召唤
function c48736598.spop(e,tp,eg,ep,ev,re,r,rp)
	local zone={}
	local flag={}
	for p=0,1 do
		-- 记录玩家 p 场上的连接区区域掩码
		zone[p]=Duel.GetLinkedZone(p)&0xff
		-- 获取玩家 p 连接区内的可用怪兽格位掩码
		local _,flag_tmp=Duel.GetLocationCount(p,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[p])
		flag[p]=(~flag_tmp)&0x7f
	end
	-- 获取玩家 0（先攻方）连接区内的可用怪兽格数量
	local ft1=Duel.GetLocationCount(0,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[0])
	-- 获取玩家 1（后攻方）连接区内的可用怪兽格数量
	local ft2=Duel.GetLocationCount(1,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[1])
	if ft1+ft2<=0 then return end
	local ct=math.min(ft1+ft2,2)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
	-- 向操作玩家发出选择要特殊召唤的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡·墓地选择1~ct只符合 spfilter 且受王家长眠之谷过滤的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c48736598.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,ct,nil,e,tp)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		while tc do
			local avail_zone=0
			for p=0,1 do
				-- 重新获取玩家 p 连接区当前最新的可用怪兽格位掩码
				local _,flag_tmp=Duel.GetLocationCount(p,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[p])
				flag[p]=(~flag_tmp)&0x7f
				if tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,p,zone[p]) then
					avail_zone=avail_zone|(flag[p]<<(p==tp and 0 or 16))
				end
			end
			-- 让玩家选择将当前怪兽特殊召唤到自己或对方场上的哪个可用连接区格子
			local sel_zone=Duel.SelectField(tp,1,LOCATION_MZONE,LOCATION_MZONE,0x00ff00ff&(~avail_zone),tc:GetCode())
			local sump=0
			if sel_zone&0xff>0 then
				sump=tp
			else
				sump=1-tp
				sel_zone=sel_zone>>16
			end
			-- 在指定玩家的指定连接区格子分步表侧表示特殊召唤当前怪兽
			Duel.SpecialSummonStep(tc,0,tp,sump,false,false,POS_FACEUP,sel_zone)
			tc=g:GetNext()
		end
		-- 完成全部特殊召唤步骤
		Duel.SpecialSummonComplete()
	end
end
-- 计数过滤器：筛选双方场上表侧表示且处于连接状态的「代码破坏者」(0x13c)怪兽
function c48736598.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x13c) and c:IsLinkState()
end
-- 效果②的目标函数：检查双方场上是否存在连接状态的「代码破坏者」怪兽且对方场上是否存在魔法·陷阱卡
function c48736598.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上是否存在至少1只连接状态的「代码破坏者」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c48736598.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查对方场上是否存在至少1张魔法或陷阱卡
		and Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) end
	-- 获取对方场上所有的魔法·陷阱卡组作为操作信息目标
	local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
	-- 设置操作信息：破坏对方场上至少1张魔法·陷阱卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果②的处理函数：按双方场上连接状态的「代码破坏者」怪兽数量，选最多该数量的对方场上魔法·陷阱卡破坏
function c48736598.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 计算双方场上表侧表示且处于连接状态的「代码破坏者」怪兽数量
	local ct=Duel.GetMatchingGroupCount(c48736598.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if ct<=0 then return end
	-- 向操作玩家发出选择要破坏的卡的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择1~ct张魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,Card.IsType,tp,0,LOCATION_ONFIELD,1,ct,nil,TYPE_SPELL+TYPE_TRAP)
	if g:GetCount()>0 then
		-- 为选中的对方魔法·陷阱卡播放被选中的提示动画
		Duel.HintSelection(g)
		-- 以效果破坏选中的魔法·陷阱卡
		Duel.Destroy(g,REASON_EFFECT)
	end
end
